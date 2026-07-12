import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/state/request_state.dart';
import '../../domain/entities/peternakan_entity.dart';
import 'peternakan_list_notifier.dart';
import 'peternakan_providers.dart';

/// State untuk aksi submit form Tambah/Edit Peternakan.
///
/// Satu notifier dipakai untuk kedua mode (create & edit) — dibedakan
/// lewat parameter [existingId] saat memanggil [submit]: null berarti
/// create (`POST`), terisi berarti update (`PATCH`).
class PeternakanFormNotifier
    extends StateNotifier<RequestState<PeternakanEntity>> {
  final Ref _ref;

  PeternakanFormNotifier(this._ref) : super(const RequestInitial());

  Future<void> submit({
    String? existingId,
    required String nama,
    required String alamat,
    required String jenisTernak,
    required int jumlahTernak,
    required String jenisPakan,
    required double latitude,
    required double longitude,
  }) async {
    state = const RequestLoading();
    try {
      final repository = _ref.read(peternakanRepositoryProvider);

      final result = existingId == null
          ? await repository.createPeternakan(
              nama: nama,
              alamat: alamat,
              jenisTernak: jenisTernak,
              jumlahTernak: jumlahTernak,
              jenisPakan: jenisPakan,
              latitude: latitude,
              longitude: longitude,
            )
          : await repository.updatePeternakan(
              id: existingId,
              nama: nama,
              alamat: alamat,
              jenisTernak: jenisTernak,
              jumlahTernak: jumlahTernak,
              jenisPakan: jenisPakan,
              latitude: latitude,
              longitude: longitude,
            );

      // Sinkronkan halaman "Peternakan Saya" & status gating supaya
      // Dashboard langsung terbuka tanpa perlu fetch ulang manual.
      _ref.read(peternakanListNotifierProvider.notifier).refresh();

      state = RequestSuccess(result);
    } on AppException catch (e) {
      state = RequestFailure(e.message);
    } catch (_) {
      state = const RequestFailure('Gagal menyimpan data peternakan.');
    }
  }

  void reset() => state = const RequestInitial();
}

final peternakanFormNotifierProvider =
    StateNotifierProvider<
      PeternakanFormNotifier,
      RequestState<PeternakanEntity>
    >((ref) {
      return PeternakanFormNotifier(ref);
    });
