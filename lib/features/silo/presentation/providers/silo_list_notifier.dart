import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/state/request_state.dart';
import '../../domain/entities/silo_entity.dart';
import 'silo_providers.dart';

/// State daftar Silo milik 1 peternakan (`GET /peternakan/{id}/silo`).
///
/// Family di-key oleh `peternakanId` karena peternak sekarang bisa
/// (secara model) berhubungan dengan lebih dari satu peternakan, dan
/// halaman "Kelola Silo" harus jelas nunjukin silo peternakan yang mana
/// — sama pola dengan `chatConversationNotifierProvider` yang di-key
/// per `roomId`.
class SiloListNotifier extends StateNotifier<RequestState<List<SiloEntity>>> {
  final Ref _ref;
  final String peternakanId;

  SiloListNotifier(this._ref, this.peternakanId)
    : super(const RequestInitial()) {
    load();
  }

  Future<void> load() async {
    state = const RequestLoading();
    try {
      final repository = _ref.read(siloRepositoryProvider);
      final list = await repository.getSiloList(peternakanId);
      state = RequestSuccess(list);
    } on AppException catch (e) {
      state = RequestFailure(e.message);
    } catch (_) {
      state = const RequestFailure('Gagal memuat daftar silo.');
    }
  }

  Future<void> refresh() => load();

  /// Return `null` kalau berhasil, atau pesan error untuk SnackBar kalau
  /// gagal. Sengaja tidak mengubah [state] ke [RequestFailure] saat
  /// gagal hapus, supaya list yang sudah tampil tidak hilang cuma
  /// gara-gara 1 aksi hapus gagal (mis. silo masih punya siklus aktif).
  Future<String?> delete(String siloId) async {
    try {
      final repository = _ref.read(siloRepositoryProvider);
      await repository.deleteSilo(siloId);
      await load();
      return null;
    } on AppException catch (e) {
      return e.message;
    } catch (_) {
      return 'Gagal menghapus silo.';
    }
  }
}

final siloListNotifierProvider =
    StateNotifierProvider.family<
      SiloListNotifier,
      RequestState<List<SiloEntity>>,
      String
    >((ref, peternakanId) {
      return SiloListNotifier(ref, peternakanId);
    });
