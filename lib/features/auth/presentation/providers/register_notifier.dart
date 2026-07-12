import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/state/request_state.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_providers.dart';

class RegisterNotifier extends StateNotifier<RequestState<UserEntity>> {
  final AuthRepository _authRepository;

  RegisterNotifier(this._authRepository) : super(const RequestInitial());

  Future<void> register({
    required String fullname,
    required String email,
    required String password,
    String? phone,
  }) async {
    state = const RequestLoading();
    try {
      final user = await _authRepository.register(
        fullname: fullname,
        email: email,
        password: password,
        phone: phone,
      );
      // Catatan: backend hanya mengembalikan data user (bukan token) saat
      // register, jadi kita TIDAK auto-login di sini. User diarahkan
      // kembali ke halaman Login untuk masuk secara manual.
      state = RequestSuccess(user);
    } on AppException catch (e) {
      state = RequestFailure(e.message);
    } catch (_) {
      state = const RequestFailure('Terjadi kesalahan yang tidak diketahui.');
    }
  }

  void reset() => state = const RequestInitial();
}

final registerNotifierProvider =
    StateNotifierProvider<RegisterNotifier, RequestState<UserEntity>>((ref) {
      final repository = ref.watch(authRepositoryProvider);
      return RegisterNotifier(repository);
    });
