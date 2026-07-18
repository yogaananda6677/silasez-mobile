import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/state/request_state.dart';
import '../../../silo/presentation/providers/silo_providers.dart';
import '../../domain/entities/fermentation_summary_entity.dart';
import 'dashboard_providers.dart';

class PeternakDashboardNotifier
    extends StateNotifier<RequestState<FermentationSummaryEntity>> {
  final Ref _ref;
  bool _isSilentRefreshRunning = false;

  PeternakDashboardNotifier(this._ref) : super(const RequestInitial()) {
    load();
  }

  Future<void> load() async {
    state = const RequestLoading();
    try {
      final repository = _ref.read(dashboardRepositoryProvider);
      final summary = await repository.getFermentationSummary();
      state = RequestSuccess(summary);
    } on AppException catch (e) {
      state = RequestFailure(e.message);
    } catch (_) {
      state = const RequestFailure('Gagal memuat data dashboard.');
    }
  }

  Future<void> refresh() => load();

  /// Polling dashboard tanpa mengganti seluruh konten dengan loading state.
  /// Data lama tetap terlihat sampai pembacaan terbaru berhasil diterima.
  Future<void> refreshSilently() async {
    if (_isSilentRefreshRunning) return;
    _isSilentRefreshRunning = true;
    try {
      final summary = await _ref
          .read(dashboardRepositoryProvider)
          .getFermentationSummary();
      state = RequestSuccess(summary);
    } catch (_) {
      // Refresh latar belakang tidak boleh menghilangkan data terakhir yang
      // masih valid. Pull-to-refresh tetap tersedia untuk retry eksplisit.
    } finally {
      _isSilentRefreshRunning = false;
    }
  }

  /// Mulai siklus fermentasi baru di [siloId], lalu refresh dashboard
  /// supaya progress card langsung nampilin data yang baru dibuat.
  /// Melempar [AppException] kalau gagal (mis. silo itu masih punya
  /// siklus yang berjalan) — dilempar lagi ke pemanggil (bottom sheet)
  /// supaya bisa ditampilkan sebagai pesan error di form, bukan cuma
  /// diam-diam gagal.
  Future<void> startFermentation({
    required String siloId,
    DateTime? startDate,
    required int plannedDurationDays,
    String? catatan,
  }) async {
    final repository = _ref.read(siloRepositoryProvider);
    await repository.startFermentation(
      siloId: siloId,
      startDate: startDate,
      plannedDurationDays: plannedDurationDays,
      catatan: catatan,
    );
    await load();
  }

  /// Tutup manual siklus fermentasi yang lagi berjalan. [status] harus
  /// `completed` atau `cancelled` (lihat `CompleteFermentationRequest`
  /// di backend).
  Future<void> finishFermentation({
    required String cycleId,
    required String status,
    String? catatan,
  }) async {
    final repository = _ref.read(siloRepositoryProvider);
    await repository.finishFermentation(
      cycleId: cycleId,
      status: status,
      catatan: catatan,
    );
    await load();
  }
}

final peternakDashboardNotifierProvider =
    StateNotifierProvider.autoDispose<
      PeternakDashboardNotifier,
      RequestState<FermentationSummaryEntity>
    >((ref) {
      return PeternakDashboardNotifier(ref);
    });
