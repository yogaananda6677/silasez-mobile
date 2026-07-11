import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/state/request_state.dart';
import '../../domain/entities/admin_summary_entity.dart';
import 'dashboard_providers.dart';

class AdminDashboardNotifier
    extends StateNotifier<RequestState<AdminSummaryEntity>> {
  final Ref _ref;

  AdminDashboardNotifier(this._ref) : super(const RequestInitial()) {
    load();
  }

  Future<void> load() async {
    state = const RequestLoading();
    try {
      final repository = _ref.read(dashboardRepositoryProvider);
      final summary = await repository.getAdminSummary();
      state = RequestSuccess(summary);
    } on AppException catch (e) {
      state = RequestFailure(e.message);
    } catch (_) {
      state = const RequestFailure('Gagal memuat data dashboard.');
    }
  }

  Future<void> refresh() => load();
}

final adminDashboardNotifierProvider =
    StateNotifierProvider<
      AdminDashboardNotifier,
      RequestState<AdminSummaryEntity>
    >((ref) {
      return AdminDashboardNotifier(ref);
    });
