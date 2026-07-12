import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/state/request_state.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/providers/session_notifier.dart';
import 'profile_providers.dart';

/// State untuk halaman Profile (Get Profile).
///
/// Sengaja dipisah dari [SessionNotifier]: Session dipakai untuk cek status
/// login secara global & ringan (dari data tersimpan), sedangkan
/// ProfileNotifier melakukan fetch terbaru ke server tiap halaman Profile
/// dibuka supaya data (mis. Total Sesi) selalu up-to-date.
class ProfileNotifier extends StateNotifier<RequestState<UserEntity>> {
  final Ref _ref;

  ProfileNotifier(this._ref) : super(const RequestInitial()) {
    load();
  }

  Future<void> load() async {
    state = const RequestLoading();
    try {
      final repository = _ref.read(profileRepositoryProvider);
      final user = await repository.getProfile();

      // Sinkronkan sesi global (mis. dipakai MainShellPage & DashboardAppBar)
      // supaya nama/foto terbaru langsung terlihat di seluruh app.
      _ref.read(sessionNotifierProvider.notifier).setActiveUser(user);

      state = RequestSuccess(user);
    } on AppException catch (e) {
      state = RequestFailure(e.message);
    } catch (_) {
      state = const RequestFailure('Gagal memuat data profil.');
    }
  }

  Future<void> refresh() => load();

  /// Dipanggil oleh Edit Profile / Upload Foto setelah berhasil supaya
  /// halaman Profile langsung menampilkan data terbaru tanpa fetch ulang.
  void updateLocalUser(UserEntity user) {
    state = RequestSuccess(user);
  }
}

final profileNotifierProvider =
    StateNotifierProvider.autoDispose<
      ProfileNotifier,
      RequestState<UserEntity>
    >((ref) {
      return ProfileNotifier(ref);
    });
