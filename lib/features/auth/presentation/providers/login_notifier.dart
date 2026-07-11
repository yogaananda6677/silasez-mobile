import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/state/request_state.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_providers.dart';
import 'session_notifier.dart';

class LoginNotifier extends StateNotifier<RequestState<UserEntity>> {
  final AuthRepository _authRepository;
  final SessionNotifier _sessionNotifier;

  LoginNotifier(this._authRepository, this._sessionNotifier)
      : super(const RequestInitial());

  Future<void> login({
    required String email,
    required String password,
  }) async {
    state = const RequestLoading();
    try {
      final user = await _authRepository.login(
        email: email,
        password: password,
      );
      _sessionNotifier.setActiveUser(user);
      state = RequestSuccess(user);
    } on AppException catch (e) {
      state = RequestFailure(e.message);
    } catch (_) {
      state = const RequestFailure('Terjadi kesalahan yang tidak diketahui.');
    }
  }

  void reset() => state = const RequestInitial();
}

final loginNotifierProvider =
    StateNotifierProvider<LoginNotifier, RequestState<UserEntity>>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  final sessionNotifier = ref.watch(sessionNotifierProvider.notifier);
  return LoginNotifier(repository, sessionNotifier);
});
