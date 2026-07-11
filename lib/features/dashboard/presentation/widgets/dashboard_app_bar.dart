import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

/// AppBar yang dipakai bersama oleh Dashboard Peternak & Dashboard Admin
/// (logo, judul, notifikasi, avatar inisial user) — sesuai desain referensi.
///
/// Dibuat reusable di sini supaya kedua halaman dashboard tidak duplicate
/// widget yang persis sama.
class DashboardAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String avatarInitial;
  final VoidCallback? onNotificationTap;

  const DashboardAppBar({
    super.key,
    required this.title,
    required this.avatarInitial,
    this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_none_rounded),
          onPressed: onNotificationTap,
        ),
        Padding(
          padding: const EdgeInsets.only(right: 16, left: 4),
          child: CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.primary,
            child: Text(
              avatarInitial.toUpperCase(),
              style: const TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
