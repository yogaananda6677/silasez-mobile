import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/state/request_state.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/admin_repository.dart';
import '../../domain/entities/admin_overview_entity.dart';

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepository(ref.watch(dioProvider));
});

class AdminNotifier extends StateNotifier<RequestState<AdminDashboardData>> {
  final Ref _ref;

  AdminNotifier(this._ref) : super(const RequestInitial()) {
    load();
  }

  Future<void> load() async {
    state = const RequestLoading();
    try {
      final repository = _ref.read(adminRepositoryProvider);
      final results = await Future.wait([
        repository.getOverview(),
        repository.getPendingDevices(),
      ]);
      state = RequestSuccess(
        AdminDashboardData(
          overview: results[0] as AdminOverviewEntity,
          pendingDevices: results[1] as List<PendingDeviceEntity>,
        ),
      );
    } on AppException catch (error) {
      state = RequestFailure(error.message);
    } catch (_) {
      state = const RequestFailure('Gagal memuat dashboard admin.');
    }
  }

  Future<String?> createPakar({
    required String fullname,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      await _ref
          .read(adminRepositoryProvider)
          .createPakar(
            fullname: fullname,
            email: email,
            phone: phone,
            password: password,
          );
      await load();
      return null;
    } on AppException catch (error) {
      return error.message;
    }
  }

  Future<String?> approveDevice({
    required String deviceId,
    required String siloId,
    required String name,
    required String type,
  }) async {
    try {
      await _ref
          .read(adminRepositoryProvider)
          .approveDevice(
            deviceId: deviceId,
            siloId: siloId,
            name: name,
            type: type,
          );
      await load();
      return null;
    } on AppException catch (error) {
      return error.message;
    }
  }
}

final adminNotifierProvider =
    StateNotifierProvider.autoDispose<
      AdminNotifier,
      RequestState<AdminDashboardData>
    >((ref) => AdminNotifier(ref));
