import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/state/request_state.dart';
import '../../../../core/notifications/push_notification_service.dart';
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
  final PushNotificationService _pushNotifications;

  SessionNotifier(this._authRepository, this._pushNotifications)
    : super(const RequestInitial());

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
      if (user != null) unawaited(_pushNotifications.syncToken());
    } catch (_) {
      state = const RequestSuccess(null);
    }
  }

  /// Dipanggil setelah login/register berhasil supaya seluruh app
  /// (mis. Home) langsung tahu siapa user yang aktif tanpa fetch ulang.
  void setActiveUser(UserEntity user) {
    state = RequestSuccess(user);
    unawaited(_pushNotifications.syncToken());
  }

  Future<void> logout() async {
    await _pushNotifications.unregisterToken();
    await _authRepository.logout();
    state = const RequestSuccess(null);
  }
}

final sessionNotifierProvider =
    StateNotifierProvider<SessionNotifier, RequestState<UserEntity?>>((ref) {
      final repository = ref.watch(authRepositoryProvider);
      final pushNotifications = PushNotificationService(ref.watch(dioProvider));
      ref.onDispose(pushNotifications.dispose);
      return SessionNotifier(repository, pushNotifications);
    });
