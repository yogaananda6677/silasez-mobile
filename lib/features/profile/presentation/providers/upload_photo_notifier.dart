import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/state/request_state.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/providers/session_notifier.dart';
import 'profile_notifier.dart';
import 'profile_providers.dart';

/// State untuk aksi Upload Foto profil.
///
/// Dipisah dari [EditProfileNotifier] karena upload foto langsung
/// terjadi saat user memilih gambar (bukan menunggu tombol "Simpan" form),
/// jadi butuh state loading sendiri agar tidak mengganggu form fullname/phone.
class UploadPhotoNotifier extends StateNotifier<RequestState<UserEntity>> {
  final Ref _ref;

  UploadPhotoNotifier(this._ref) : super(const RequestInitial());

  Future<void> upload(File photoFile) async {
    state = const RequestLoading();
    try {
      final repository = _ref.read(profileRepositoryProvider);
      final user = await repository.uploadPhoto(photoFile);

      _ref.read(profileNotifierProvider.notifier).updateLocalUser(user);
      _ref.read(sessionNotifierProvider.notifier).setActiveUser(user);

      state = RequestSuccess(user);
    } on AppException catch (e) {
      state = RequestFailure(e.message);
    } catch (_) {
      state = const RequestFailure('Gagal mengunggah foto profil.');
    }
  }

  void reset() => state = const RequestInitial();
}

final uploadPhotoNotifierProvider =
    StateNotifierProvider<UploadPhotoNotifier, RequestState<UserEntity>>((ref) {
      return UploadPhotoNotifier(ref);
    });
