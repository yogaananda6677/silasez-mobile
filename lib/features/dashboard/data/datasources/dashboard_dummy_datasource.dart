import '../../domain/entities/activity_entity.dart';
import '../../domain/entities/admin_summary_entity.dart';
import '../../domain/entities/sensor_reading_entity.dart';

/// ============================================================
/// ⚠️ SUMBER DATA DUMMY — BUKAN DARI API ASLI ⚠️
/// ============================================================
/// File ini HANYA sementara. Backend belum punya endpoint untuk:
///   - Sensor & SensorLog (suhu, kadar air, pH, tekanan gas)
///   - Statistik lintas pengguna (total pengguna, sesi aktif, aktivitas)
///
/// Modelnya sudah ada di database backend (`app/models/sensor.py`,
/// `sensor_log.py`) tapi belum ada schema/service/router-nya.
///
/// Silo & progres fermentasi TIDAK lagi dummy — sudah pakai API asli
/// lewat fitur `features/silo` (lihat `DashboardRepositoryImpl`).
///
/// KETIKA API ASLI SUDAH SIAP:
/// Ganti isi method di bawah ini dengan pemanggilan Dio ke endpoint asli
/// (pola sama seperti remote datasource fitur lain, mis. Peternakan/Silo),
/// lalu hapus file ini.
/// Tidak perlu mengubah entity, repository, providers, atau UI manapun.
/// ============================================================
class DashboardDummyDataSource {
  const DashboardDummyDataSource();

  List<SensorReadingEntity> getDummySensorReadings() {
    return const [
      SensorReadingEntity(
        label: 'SUHU',
        value: '32',
        unit: '°C',
        status: 'Normal',
        type: SensorType.suhu,
      ),
      SensorReadingEntity(
        label: 'KADAR AIR',
        value: '60',
        unit: '%',
        status: 'Ideal',
        type: SensorType.kadarAir,
      ),
      SensorReadingEntity(
        label: 'TINGKAT pH',
        value: '4.5',
        unit: '',
        status: 'Stabil',
        type: SensorType.ph,
      ),
      SensorReadingEntity(
        label: 'TEKANAN GAS',
        value: '20',
        unit: '',
        status: 'Normal',
        type: SensorType.methane,
      ),
    ];
  }

  AdminSummaryEntity getDummyAdminSummary() {
    return const AdminSummaryEntity(
      totalUsers: 12,
      activeSessions: 8,
      needsAttentionCount: 1,
      userStatuses: [
        UserStatusEntity(
          name: 'Wildan',
          statusLabel: 'Aktif - Fermentasi Baik',
          level: UserStatusLevel.normal,
        ),
        UserStatusEntity(
          name: 'Siti Rahayu',
          statusLabel: 'Peringatan Suhu',
          level: UserStatusLevel.warning,
        ),
        UserStatusEntity(
          name: 'Budi Santoso',
          statusLabel: 'Stabil',
          level: UserStatusLevel.normal,
        ),
      ],
      recentActivities: [
        ActivityEntity(
          actorName: 'Siti Rahayu',
          description: 'menerima peringatan suhu pada Silo A.',
          timeAgo: '10 Menit yang lalu',
          level: UserStatusLevel.warning,
        ),
        ActivityEntity(
          actorName: 'Wildan',
          description: 'berhasil menyelesaikan siklus fermentasi.',
          timeAgo: '1 Jam yang lalu',
          level: UserStatusLevel.normal,
        ),
        ActivityEntity(
          actorName: 'Ahmad',
          description: 'memulai sesi baru.',
          timeAgo: '3 Jam yang lalu',
          level: UserStatusLevel.normal,
        ),
      ],
    );
  }
}
