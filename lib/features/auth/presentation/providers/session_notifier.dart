import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/state/request_state.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_providers.dart';

/// Menyimpan status sesi user secara global (dipakai splash untuk
/// auto-login, dan halaman manapun untuk logout/tampilkan nama user).
///
/// ```RequestState<UserEntity?>```:
/// - Loading  -> sedang cek token tersimpan
/// - Success(null)   -> tidak ada sesi (harus ke Login)
/// - Success(user)   -> sesi aktif (langsung ke Home)
/// - Failure  -> gagal membaca storage (anggap tidak ada sesi)
class SessionNotifier extends StateNotifier<RequestState<UserEntity?>> {
  final AuthRepository _authRepository;

  SessionNotifier(this._authRepository) : super(const RequestInitial());

  Future<void> checkSession() async {
    state = const RequestLoading();
    try {
      final hasSession = await _authRepository.hasActiveSession();
      if (!hasSession) {
        state = const RequestSuccess(null);
        return;
      }
      final user = await _authRepository.getSavedUser();
      state = RequestSuccess(user);
    } catch (_) {
      state = const RequestSuccess(null);
    }
  }

  /// Dipanggil setelah login/register berhasil supaya seluruh app
  /// (mis. Home) langsung tahu siapa user yang aktif tanpa fetch ulang.
  void setActiveUser(UserEntity user) {
    state = RequestSuccess(user);
  }

  Future<void> logout() async {
    await _authRepository.logout();
    state = const RequestSuccess(null);
  }
}

final sessionNotifierProvider =
    StateNotifierProvider<SessionNotifier, RequestState<UserEntity?>>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return SessionNotifier(repository);
});
