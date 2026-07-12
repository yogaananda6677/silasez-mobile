import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/state/request_state.dart';
import '../../domain/entities/silo_entity.dart';
import 'silo_list_notifier.dart';
import 'silo_providers.dart';

/// State untuk aksi submit form Tambah/Edit Silo.
///
/// Satu notifier dipakai untuk kedua mode (create & edit), dibedakan
/// lewat parameter [existingId] saat memanggil [submit] — sama pola
/// dengan `PeternakanFormNotifier`. Update Silo (nama/kapasitas/status)
/// dilakukan lewat repository terpisah karena butuh endpoint `PATCH`
/// yang berbeda dari `POST` create.
class SiloFormNotifier extends StateNotifier<RequestState<SiloEntity>> {
  final Ref _ref;

  SiloFormNotifier(this._ref) : super(const RequestInitial());

  Future<void> submit({
    required String peternakanId,
    String? existingId,
    required String nama,
    required int kapasitas,
  }) async {
    state = const RequestLoading();
    try {
      final repository = _ref.read(siloRepositoryProvider);

      final result = existingId == null
          ? await repository.createSilo(
              peternakanId: peternakanId,
              nama: nama,
              kapasitas: kapasitas,
            )
          : await repository.updateSilo(
              siloId: existingId,
              nama: nama,
              kapasitas: kapasitas,
            );

      // Sinkronkan halaman "Kelola Silo" supaya langsung nampilin data
      // baru tanpa perlu pull-to-refresh manual.
      _ref.read(siloListNotifierProvider(peternakanId).notifier).refresh();

      state = RequestSuccess(result);
    } on AppException catch (e) {
      state = RequestFailure(e.message);
    } catch (_) {
      state = const RequestFailure('Gagal menyimpan data silo.');
    }
  }

  void reset() => state = const RequestInitial();
}

final siloFormNotifierProvider =
    StateNotifierProvider<SiloFormNotifier, RequestState<SiloEntity>>((ref) {
      return SiloFormNotifier(ref);
    });
