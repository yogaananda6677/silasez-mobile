import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../history/domain/entities/history_entity.dart';
import '../../data/pakar_repository.dart';
import '../../domain/entities/pakar_monitoring_entity.dart';

final pakarRepositoryProvider = Provider<PakarRepository>((ref) {
  return PakarRepository(ref.watch(dioProvider));
});

final pakarFarmsProvider =
    FutureProvider.autoDispose<List<PakarFarmSummaryEntity>>((ref) {
      return ref.watch(pakarRepositoryProvider).getFarms();
    });

final pakarFarmDetailProvider = FutureProvider.autoDispose
    .family<PakarFarmDetailEntity, String>((ref, id) {
      return ref.watch(pakarRepositoryProvider).getFarmDetail(id);
    });

final pakarFarmHistoryProvider = FutureProvider.autoDispose
    .family<FermentationHistoryEntity, String>((ref, id) {
      return ref.watch(pakarRepositoryProvider).getFarmHistory(id);
    });
