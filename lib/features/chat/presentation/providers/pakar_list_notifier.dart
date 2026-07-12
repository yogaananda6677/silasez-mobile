import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/state/request_state.dart';
import '../../domain/entities/pakar_entity.dart';
import 'chat_providers.dart';

/// Daftar pakar untuk ditampilkan di modal "Pilih Pakar".
class PakarListNotifier extends StateNotifier<RequestState<List<PakarEntity>>> {
  final Ref _ref;

  PakarListNotifier(this._ref) : super(const RequestInitial());

  Future<void> loadPakarList() async {
    state = const RequestLoading();
    try {
      final repository = _ref.read(chatRepositoryProvider);
      final list = await repository.getPakarList();
      state = RequestSuccess(list);
    } on AppException catch (e) {
      state = RequestFailure(e.message);
    } catch (_) {
      state = const RequestFailure('Gagal memuat daftar pakar.');
    }
  }
}

final pakarListNotifierProvider =
    StateNotifierProvider<PakarListNotifier, RequestState<List<PakarEntity>>>((
      ref,
    ) {
      return PakarListNotifier(ref);
    });
