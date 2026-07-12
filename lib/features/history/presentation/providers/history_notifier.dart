import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/state/request_state.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../auth/presentation/providers/session_notifier.dart';
import '../../data/history_repository.dart';
import '../../domain/entities/history_entity.dart';

final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  return HistoryRepository(ref.watch(dioProvider));
});

class HistoryNotifier
    extends StateNotifier<RequestState<FermentationHistoryEntity>> {
  final Ref _ref;

  HistoryNotifier(this._ref) : super(const RequestInitial()) {
    load();
  }

  Future<void> load() async {
    state = const RequestLoading();
    try {
      final data = await _ref
          .read(historyRepositoryProvider)
          .getFirstAccessibleHistory(isPakar: _isPakar());
      state = RequestSuccess(data);
    } on AppException catch (error) {
      state = RequestFailure(error.message);
    } catch (_) {
      state = const RequestFailure('Gagal memuat riwayat fermentasi.');
    }
  }

  bool _isPakar() {
    final session = _ref.read(sessionNotifierProvider);
    return switch (session) {
      RequestSuccess(:final data) => data?.role == 'pakar',
      _ => false,
    };
  }
}

final historyNotifierProvider =
    StateNotifierProvider.autoDispose<
      HistoryNotifier,
      RequestState<FermentationHistoryEntity>
    >((ref) => HistoryNotifier(ref));
