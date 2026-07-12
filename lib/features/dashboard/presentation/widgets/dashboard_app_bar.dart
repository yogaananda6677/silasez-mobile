import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/state/request_state.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/providers/session_notifier.dart';
import '../../../notification/presentation/notification_notifier.dart';
import '../../../notification/presentation/notification_sheet.dart';

enum _AccountAction { information, logout }

class DashboardAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final String title;

  const DashboardAppBar({super.key, required this.title});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionNotifierProvider);
    final user = switch (session) {
      RequestSuccess(:final data) => data,
      _ => null,
    };
    final notificationState = ref.watch(notificationNotifierProvider);
    final unread = switch (notificationState) {
      RequestSuccess(:final data) => data.unreadCount,
      _ => 0,
    };

    return AppBar(
      title: Text(title),
      actions: [
        IconButton(
          tooltip: 'Notifikasi',
          onPressed: () => showNotificationSheet(context),
          icon: Badge(
            isLabelVisible: unread > 0,
            label: Text(unread > 99 ? '99+' : '$unread'),
            child: const Icon(Icons.notifications_none_rounded),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 12, left: 2),
          child: PopupMenuButton<_AccountAction>(
            tooltip: 'Menu akun',
            onSelected: (action) {
              if (action == _AccountAction.information && user != null) {
                _showAccountInformation(context, user);
              } else if (action == _AccountAction.logout) {
                _confirmLogout(context, ref);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: _AccountAction.information,
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.person_outline_rounded),
                  title: Text('Informasi Akun'),
                ),
              ),
              PopupMenuItem(
                value: _AccountAction.logout,
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.logout_rounded, color: AppColors.error),
                  title: Text(
                    'Keluar',
                    style: TextStyle(color: AppColors.error),
                  ),
                ),
              ),
            ],
            child: _DashboardAvatar(user: user),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Sesi saat ini akan diakhiri.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await ref.read(sessionNotifierProvider.notifier).logout();
      if (context.mounted) context.go(AppRouter.login);
    }
  }

  void _showAccountInformation(BuildContext context, UserEntity user) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Informasi Akun'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _DashboardAvatar(user: user, radius: 34),
            const SizedBox(height: 14),
            Text(
              user.fullname,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            const SizedBox(height: 4),
            Text(
              user.email,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 4),
            Text(
              user.phone?.isNotEmpty == true
                  ? user.phone!
                  : 'Nomor telepon belum diisi',
            ),
            const SizedBox(height: 6),
            Chip(label: Text(_role(user.role))),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  String _role(String role) => switch (role) {
    'admin' => 'Admin',
    'pakar' => 'Pakar / Teknisi',
    _ => 'Peternak',
  };

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _DashboardAvatar extends StatelessWidget {
  final UserEntity? user;
  final double radius;

  const _DashboardAvatar({required this.user, this.radius = 17});

  @override
  Widget build(BuildContext context) {
    final photo = user?.photoUrl;
    final hasPhoto = photo != null && photo.isNotEmpty;
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.primary.withValues(alpha: .18),
      backgroundImage: hasPhoto
          ? NetworkImage(ApiEndpoints.resolveMediaUrl(photo))
          : null,
      child: hasPhoto
          ? null
          : Text(
              user?.fullname.isNotEmpty == true
                  ? user!.fullname[0].toUpperCase()
                  : 'U',
              style: TextStyle(
                color: AppColors.darkGreen,
                fontWeight: FontWeight.bold,
                fontSize: radius * .75,
              ),
            ),
    );
  }
}
