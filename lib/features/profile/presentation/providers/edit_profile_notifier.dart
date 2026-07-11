import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/state/request_state.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/providers/session_notifier.dart';
import 'profile_notifier.dart';
import 'profile_providers.dart';

/// State untuk aksi submit form Edit Profile (fullname & phone).
class EditProfileNotifier extends StateNotifier<RequestState<UserEntity>> {
  final Ref _ref;

  EditProfileNotifier(this._ref) : super(const RequestInitial());

  Future<void> submit({
    required String fullname,
    String? phone,
  }) async {
    state = const RequestLoading();
    try {
      final repository = _ref.read(profileRepositoryProvider);
      final user = await repository.updateProfile(
        fullname: fullname,
        phone: phone,
      );

      // Sinkronkan halaman Profile & sesi global supaya perubahan
      // langsung terlihat tanpa perlu fetch ulang manual.
      _ref.read(profileNotifierProvider.notifier).updateLocalUser(user);
      _ref.read(sessionNotifierProvider.notifier).setActiveUser(user);

      state = RequestSuccess(user);
    } on AppException catch (e) {
      state = RequestFailure(e.message);
    } catch (_) {
      state = const RequestFailure('Gagal menyimpan perubahan profil.');
    }
  }

  void reset() => state = const RequestInitial();
}

final editProfileNotifierProvider =
    StateNotifierProvider<EditProfileNotifier, RequestState<UserEntity>>((ref) {
  return EditProfileNotifier(ref);
});
