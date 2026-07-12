import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/state/request_state.dart';
import '../domain/notification_entity.dart';
import 'notification_notifier.dart';

Future<void> showNotificationSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const FractionallySizedBox(
      heightFactor: .78,
      child: _NotificationSheet(),
    ),
  );
}

class _NotificationSheet extends ConsumerStatefulWidget {
  const _NotificationSheet();

  @override
  ConsumerState<_NotificationSheet> createState() => _NotificationSheetState();
}

class _NotificationSheetState extends ConsumerState<_NotificationSheet> {
  String _category = 'all';

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationNotifierProvider);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 12, 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Notifikasi',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              if (state case RequestSuccess(
                :final data,
              ) when data.unreadCount > 0)
                TextButton(
                  onPressed: () => ref
                      .read(notificationNotifierProvider.notifier)
                      .markAllRead(),
                  child: const Text('Baca semua'),
                ),
            ],
          ),
        ),
        const Divider(height: 1),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              _categoryChip('all', 'Semua'),
              _categoryChip('fermentation', 'Fermentasi'),
              _categoryChip('chat', 'Chat'),
              _categoryChip('device', 'Perangkat'),
              _categoryChip('system', 'Sistem'),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: switch (state) {
            RequestInitial() || RequestLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            RequestFailure(:final message) => Center(child: Text(message)),
            RequestSuccess(:final data) =>
              _filtered(data.items).isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.notifications_none_rounded,
                            size: 48,
                            color: AppColors.textSecondary,
                          ),
                          SizedBox(height: 10),
                          Text('Belum ada notifikasi.'),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () => ref
                          .read(notificationNotifierProvider.notifier)
                          .load(),
                      child: ListView.separated(
                        itemCount: _filtered(data.items).length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) => _NotificationTile(
                          item: _filtered(data.items)[index],
                        ),
                      ),
                    ),
          },
        ),
      ],
    );
  }

  List<NotificationEntity> _filtered(List<NotificationEntity> items) {
    if (_category == 'all') return items;
    return items.where((item) => item.category == _category).toList();
  }

  Widget _categoryChip(String value, String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _category == value,
        onSelected: (_) => setState(() => _category = value),
      ),
    );
  }
}

class _NotificationTile extends ConsumerWidget {
  final NotificationEntity item;
  const _NotificationTile({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      tileColor: item.isRead ? null : AppColors.primary.withValues(alpha: .07),
      leading: CircleAvatar(
        backgroundColor: _color.withValues(alpha: .14),
        child: Icon(_icon, color: _color),
      ),
      title: Text(
        item.title,
        style: TextStyle(
          fontWeight: item.isRead ? FontWeight.w500 : FontWeight.bold,
        ),
      ),
      subtitle: Text(
        '${item.message}\n${_time(item.createdAt)}',
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
      isThreeLine: true,
      trailing: item.isRead
          ? null
          : const Icon(Icons.circle, size: 9, color: AppColors.primary),
      onTap: item.isRead
          ? null
          : () => ref
                .read(notificationNotifierProvider.notifier)
                .markRead(item.id),
    );
  }

  Color get _color => switch (item.type) {
    'warning' => AppColors.warning,
    'danger' => AppColors.error,
    _ => AppColors.primary,
  };
  IconData get _icon => switch (item.category) {
    'chat' => Icons.chat_bubble_outline_rounded,
    'device' => Icons.sensors_rounded,
    'fermentation' when item.type == 'warning' => Icons.warning_amber_rounded,
    'fermentation' => Icons.eco_outlined,
    _ => Icons.notifications_outlined,
  };

  String _time(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    if (difference.inMinutes < 1) return 'Baru saja';
    if (difference.inHours < 1) return '${difference.inMinutes} menit lalu';
    if (difference.inDays < 1) return '${difference.inHours} jam lalu';
    return '${difference.inDays} hari lalu';
  }
}
