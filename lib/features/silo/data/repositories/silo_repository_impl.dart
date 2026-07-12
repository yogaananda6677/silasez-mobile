import '../../domain/entities/fermentation_cycle_entity.dart';
import '../../domain/entities/silo_entity.dart';
import '../../domain/repositories/silo_repository.dart';
import '../datasources/silo_remote_datasource.dart';

class SiloRepositoryImpl implements SiloRepository {
  final SiloRemoteDataSource _remoteDataSource;

  SiloRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<SiloEntity>> getSiloList(String peternakanId) async {
    final models = await _remoteDataSource.getSiloList(peternakanId);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<SiloEntity> createSilo({
    required String peternakanId,
    required String nama,
    required int kapasitas,
  }) async {
    final model = await _remoteDataSource.createSilo(
      peternakanId: peternakanId,
      nama: nama,
      kapasitas: kapasitas,
    );
    return model.toEntity();
  }

  @override
  Future<void> deleteSilo(String siloId) {
    return _remoteDataSource.deleteSilo(siloId);
  }

  @override
  Future<SiloEntity> updateSilo({
    required String siloId,
    String? nama,
    int? kapasitas,
  }) async {
    final model = await _remoteDataSource.updateSilo(
      siloId: siloId,
      nama: nama,
      kapasitas: kapasitas,
    );
    return model.toEntity();
  }

  @override
  Future<FermentationCycleEntity?> getActiveFermentation(String siloId) async {
    final model = await _remoteDataSource.getActiveFermentation(siloId);
    return model?.toEntity();
  }

  @override
  Future<List<FermentationCycleEntity>> getFermentationHistory(
    String siloId,
  ) async {
    final models = await _remoteDataSource.getFermentationHistory(siloId);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<FermentationCycleEntity> startFermentation({
    required String siloId,
    DateTime? startDate,
    required int plannedDurationDays,
    String? catatan,
  }) async {
    final model = await _remoteDataSource.startFermentation(
      siloId: siloId,
      startDate: startDate,
      plannedDurationDays: plannedDurationDays,
      catatan: catatan,
    );
    return model.toEntity();
  }

  @override
  Future<FermentationCycleEntity> finishFermentation({
    required String cycleId,
    required String status,
    String? catatan,
  }) async {
    final model = await _remoteDataSource.finishFermentation(
      cycleId: cycleId,
      status: status,
      catatan: catatan,
    );
    return model.toEntity();
  }
}
