import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/state/request_state.dart';
import 'profile_providers.dart';

/// State untuk aksi submit form Ubah Kata Sandi.
/// Memakai `bool` sebagai data sukses (tidak ada payload user yang berubah).
class ChangePasswordNotifier extends StateNotifier<RequestState<bool>> {
  final Ref _ref;

  ChangePasswordNotifier(this._ref) : super(const RequestInitial());

  Future<void> submit({
    required String oldPassword,
    required String newPassword,
  }) async {
    state = const RequestLoading();
    try {
      final repository = _ref.read(profileRepositoryProvider);
      await repository.changePassword(
        oldPassword: oldPassword,
        newPassword: newPassword,
      );
      state = const RequestSuccess(true);
    } on AppException catch (e) {
      state = RequestFailure(e.message);
    } catch (_) {
      state = const RequestFailure('Gagal mengubah kata sandi.');
    }
  }

  void reset() => state = const RequestInitial();
}

final changePasswordNotifierProvider =
    StateNotifierProvider<ChangePasswordNotifier, RequestState<bool>>((ref) {
      return ChangePasswordNotifier(ref);
    });
