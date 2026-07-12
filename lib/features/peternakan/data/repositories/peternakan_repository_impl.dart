import '../../domain/entities/peternakan_entity.dart';
import '../../domain/repositories/peternakan_repository.dart';
import '../datasources/peternakan_remote_datasource.dart';

class PeternakanRepositoryImpl implements PeternakanRepository {
  final PeternakanRemoteDataSource _remoteDataSource;

  PeternakanRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<PeternakanEntity>> getPeternakanList() async {
    final list = await _remoteDataSource.getList();
    return list.map((model) => model.toEntity()).toList();
  }

  @override
  Future<PeternakanEntity> getPeternakanDetail(String id) async {
    final model = await _remoteDataSource.getDetail(id);
    return model.toEntity();
  }

  @override
  Future<PeternakanEntity> createPeternakan({
    required String nama,
    required String alamat,
    required String jenisTernak,
    required int jumlahTernak,
    required String jenisPakan,
    required double latitude,
    required double longitude,
  }) async {
    final model = await _remoteDataSource.create(
      nama: nama,
      alamat: alamat,
      jenisTernak: jenisTernak,
      jumlahTernak: jumlahTernak,
      jenisPakan: jenisPakan,
      latitude: latitude,
      longitude: longitude,
    );
    return model.toEntity();
  }

  @override
  Future<PeternakanEntity> updatePeternakan({
    required String id,
    required String nama,
    required String alamat,
    required String jenisTernak,
    required int jumlahTernak,
    required String jenisPakan,
    required double latitude,
    required double longitude,
  }) async {
    final model = await _remoteDataSource.update(
      id: id,
      nama: nama,
      alamat: alamat,
      jenisTernak: jenisTernak,
      jumlahTernak: jumlahTernak,
      jenisPakan: jenisPakan,
      latitude: latitude,
      longitude: longitude,
    );
    return model.toEntity();
  }

  @override
  Future<void> deletePeternakan(String id) {
    return _remoteDataSource.delete(id);
  }
}
