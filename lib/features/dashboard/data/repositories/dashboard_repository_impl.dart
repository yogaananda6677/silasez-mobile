import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../peternakan/domain/repositories/peternakan_repository.dart';
import '../../../silo/domain/entities/fermentation_cycle_entity.dart';
import '../../../silo/domain/entities/silo_entity.dart';
import '../../../silo/domain/repositories/silo_repository.dart';
import '../../domain/entities/admin_summary_entity.dart';
import '../../domain/entities/fermentation_summary_entity.dart';
import '../../domain/entities/sensor_reading_entity.dart';
import '../../domain/entities/sensor_chart_entity.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_dummy_datasource.dart';
import '../datasources/dashboard_remote_datasource.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final PeternakanRepository _peternakanRepository;
  final SiloRepository _siloRepository;
  final DashboardDummyDataSource _dummyDataSource;
  final DashboardRemoteDataSource _remoteDataSource;

  DashboardRepositoryImpl(
    this._peternakanRepository,
    this._siloRepository,
    this._dummyDataSource,
    this._remoteDataSource,
  );

  @override
  Future<FermentationSummaryEntity> getFermentationSummary() async {
    // Dashboard saat ini fokus ke 1 peternakan per user (sesuai alur
    // PeternakanGatePage yang memastikan minimal 1 peternakan sebelum
    // Dashboard bisa dibuka). Multi-peternakan per user belum didukung
    // di UI manapun, jadi ambil yang pertama saja.
    String peternakanId = '';
    String peternakanName = 'Peternakan Saya';
    try {
      final list = await _peternakanRepository.getPeternakanList();
      if (list.isNotEmpty) {
        peternakanId = list.first.id;
        peternakanName = list.first.nama;
      }
    } on AppException catch (e) {
      AppLogger.w('Gagal mengambil data peternakan: ${e.message}');
    }

    if (peternakanId.isEmpty) {
      return FermentationSummaryEntity(
        peternakanId: '',
        peternakanName: peternakanName,
        allSilos: const [],
        selectedSiloId: null,
        siloName: '-',
        hasActiveFermentation: false,
        cycleId: null,
        currentDay: 0,
        totalDay: 0,
        startDate: null,
        endDate: null,
        startDayName: null,
        endDayName: null,
        isOverdue: false,
        fermentationStatus: 'Belum Ada Peternakan',
        isLiveMonitoringActive: false,
        isMonitoringPhase: false,
        sensors: const [],
      );
    }

    List<SiloEntity> silos = const [];
    try {
      silos = await _siloRepository.getSiloList(peternakanId);
    } on AppException catch (e) {
      AppLogger.w('Gagal mengambil daftar silo: ${e.message}');
    }

    if (silos.isEmpty) {
      return FermentationSummaryEntity(
        peternakanId: peternakanId,
        peternakanName: peternakanName,
        allSilos: const [],
        selectedSiloId: null,
        siloName: '-',
        hasActiveFermentation: false,
        cycleId: null,
        currentDay: 0,
        totalDay: 0,
        startDate: null,
        endDate: null,
        startDayName: null,
        endDayName: null,
        isOverdue: false,
        fermentationStatus: 'Belum Ada Silo',
        isLiveMonitoringActive: false,
        isMonitoringPhase: false,
        sensors: const [],
      );
    }

    // Cari silo pertama yang lagi punya siklus RUNNING buat disorot di
    // dashboard. Silo lain tetap ikut dikirim lewat [allSilos] biar UI
    // bisa nampilin pemilih kalau peternak mau lihat/mulai fermentasi
    // di silo lainnya.
    SiloEntity highlightedSilo = silos.first;
    FermentationCycleEntity? activeCycle;

    for (final silo in silos) {
      try {
        final cycle = await _siloRepository.getActiveFermentation(silo.id);
        if (cycle != null) {
          highlightedSilo = silo;
          activeCycle = cycle;
          break;
        }
      } on AppException catch (e) {
        AppLogger.w(
          'Gagal mengecek fermentasi aktif silo ${silo.id}: ${e.message}',
        );
      }
    }

    final latestReading = await _remoteDataSource.getLatestSensorReading(
      highlightedSilo.id,
    );
    final sensors = latestReading == null
        ? const <SensorReadingEntity>[]
        : _toSensorReadings(latestReading);

    if (activeCycle == null) {
      return FermentationSummaryEntity(
        peternakanId: peternakanId,
        peternakanName: peternakanName,
        allSilos: silos,
        selectedSiloId: highlightedSilo.id,
        siloName: highlightedSilo.nama,
        hasActiveFermentation: false,
        cycleId: null,
        currentDay: 0,
        totalDay: 0,
        startDate: null,
        endDate: null,
        startDayName: null,
        endDayName: null,
        isOverdue: false,
        fermentationStatus: latestReading?.phase == 'monitoring'
            ? 'FASE MONITORING - TANPA KLASIFIKASI'
            : 'Belum Ada Fermentasi Berjalan',
        isLiveMonitoringActive: latestReading != null,
        isMonitoringPhase: latestReading?.phase == 'monitoring',
        sensors: sensors,
      );
    }

    final isMonitoringPhase =
        latestReading?.phase == 'monitoring' ||
        activeCycle.currentDay > activeCycle.plannedDurationDays;

    return FermentationSummaryEntity(
      peternakanId: peternakanId,
      peternakanName: peternakanName,
      allSilos: silos,
      selectedSiloId: highlightedSilo.id,
      siloName: highlightedSilo.nama,
      hasActiveFermentation: true,
      cycleId: activeCycle.id,
      currentDay: activeCycle.currentDay,
      totalDay: activeCycle.plannedDurationDays,
      startDate: activeCycle.startDate,
      endDate: activeCycle.endDate,
      startDayName: activeCycle.startDayName,
      endDayName: activeCycle.endDayName,
      isOverdue: activeCycle.isOverdue,
      fermentationStatus: isMonitoringPhase
          ? 'PERIODE FERMENTASI 21 HARI SELESAI'
          : 'FERMENTASI BERJALAN BAIK',
      isLiveMonitoringActive: latestReading != null,
      isMonitoringPhase: isMonitoringPhase,
      sensors: sensors,
    );
  }

  List<SensorReadingEntity> _toSensorReadings(
    LatestSensorReadingModel reading,
  ) {
    String number(double value) {
      return value == value.roundToDouble()
          ? value.toStringAsFixed(0)
          : value.toStringAsFixed(1);
    }

    return [
      SensorReadingEntity(
        label: 'SUHU',
        value: number(reading.temperature),
        unit: '°C',
        status: 'Data terbaru',
        type: SensorType.suhu,
      ),
      SensorReadingEntity(
        label: 'KADAR AIR',
        value: number(reading.waterContent),
        unit: '%',
        status: 'Data terbaru',
        type: SensorType.kadarAir,
      ),
      SensorReadingEntity(
        label: 'TINGKAT pH',
        value: number(reading.ph),
        unit: '',
        status: 'Data terbaru',
        type: SensorType.ph,
      ),
      SensorReadingEntity(
        label: 'DELTA GAS',
        value: number(reading.deltaGas),
        unit: 'Δ',
        status: 'Data terbaru',
        type: SensorType.deltaGas,
      ),
    ];
  }

  @override
  Future<SensorChartEntity> getSensorChart({
    required String siloId,
    int dayFrom = 1,
    int dayTo = 5,
    int? selectedDay,
    String? fermentationCycleId,
  }) {
    return _remoteDataSource.getSensorChart(
      siloId: siloId,
      dayFrom: dayFrom,
      dayTo: dayTo,
      selectedDay: selectedDay,
      fermentationCycleId: fermentationCycleId,
    );
  }

  @override
  Future<AdminSummaryEntity> getAdminSummary() async {
    // 100% dummy, belum ada endpoint statistik lintas pengguna.
    return _dummyDataSource.getDummyAdminSummary();
  }
}
