import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/state/request_state.dart';
import '../../auth/presentation/providers/auth_providers.dart';
import '../data/notification_repository.dart';
import '../domain/notification_entity.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository(ref.watch(dioProvider));
});

class NotificationNotifier
    extends StateNotifier<RequestState<NotificationData>> {
  final Ref _ref;
  Timer? _pollTimer;

  NotificationNotifier(this._ref) : super(const RequestInitial()) {
    load();
    _pollTimer = Timer.periodic(const Duration(seconds: 15), (_) => load());
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> load() async {
    try {
      final data = await _ref
          .read(notificationRepositoryProvider)
          .getNotifications();
      state = RequestSuccess(data);
    } on AppException catch (error) {
      state = RequestFailure(error.message);
    }
  }

  Future<void> markRead(String id) async {
    await _ref.read(notificationRepositoryProvider).markRead(id);
    await load();
  }

  Future<void> markAllRead() async {
    await _ref.read(notificationRepositoryProvider).markAllRead();
    await load();
  }
}

final notificationNotifierProvider =
    StateNotifierProvider.autoDispose<
      NotificationNotifier,
      RequestState<NotificationData>
    >((ref) => NotificationNotifier(ref));
