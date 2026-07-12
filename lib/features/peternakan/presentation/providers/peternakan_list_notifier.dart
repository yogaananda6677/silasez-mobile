import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/state/request_state.dart';
import '../../domain/entities/peternakan_entity.dart';
import 'peternakan_providers.dart';

/// State daftar Peternakan milik user (`GET /peternakan`).
///
/// Dipakai untuk dua hal:
/// - Menampilkan halaman "Peternakan Saya" di Profile (List, Phase 4).
/// - Gating: [PeternakanGatePage] mengecek apakah list ini kosong untuk
///   memutuskan user diarahkan ke Dashboard atau dipaksa mengisi
///   peternakan dulu.
class PeternakanListNotifier
    extends StateNotifier<RequestState<List<PeternakanEntity>>> {
  final Ref _ref;

  PeternakanListNotifier(this._ref) : super(const RequestInitial()) {
    load();
  }

  Future<void> load() async {
    state = const RequestLoading();
    try {
      final repository = _ref.read(peternakanRepositoryProvider);
      final list = await repository.getPeternakanList();
      state = RequestSuccess(list);
    } on AppException catch (e) {
      state = RequestFailure(e.message);
    } catch (_) {
      state = const RequestFailure('Gagal memuat data peternakan.');
    }
  }

  Future<void> refresh() => load();

  /// Hapus satu peternakan lalu muat ulang list.
  ///
  /// Return `null` jika berhasil, atau pesan error untuk ditampilkan lewat
  /// SnackBar jika gagal. Sengaja tidak mengubah [state] jadi
  /// [RequestFailure] saat gagal hapus, supaya list yang sudah tampil
  /// tidak hilang hanya karena satu aksi hapus gagal.
  Future<String?> delete(String id) async {
    try {
      final repository = _ref.read(peternakanRepositoryProvider);
      await repository.deletePeternakan(id);
      await load();
      return null;
    } on AppException catch (e) {
      return e.message;
    } catch (_) {
      return 'Gagal menghapus data peternakan.';
    }
  }
}

final peternakanListNotifierProvider =
    StateNotifierProvider.autoDispose<
      PeternakanListNotifier,
      RequestState<List<PeternakanEntity>>
    >((ref) {
      return PeternakanListNotifier(ref);
    });
