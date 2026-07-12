import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/providers/session_notifier.dart';
import '../providers/profile_notifier.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/profile_menu_tile.dart';

/// Halaman utama tab Profile (Phase 3).
///
/// Menampilkan data akun user (foto, nama, email, role, telepon) dan
/// menu pengaturan (Edit Profil, Ubah Kata Sandi, Keluar).
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Apakah Anda yakin ingin keluar dari akun ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profileNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: RefreshIndicator(
        onRefresh: () => ref.read(profileNotifierProvider.notifier).refresh(),
        child: AsyncStateView<UserEntity>(
          state: state,
          onRetry: () => ref.read(profileNotifierProvider.notifier).load(),
          onSuccess: (context, user) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _ProfileHeader(user: user),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Edit Profil'),
                        onPressed: () =>
                            context.push(AppRouter.editProfile, extra: user),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  'Informasi Akun',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _InfoRow(
                        icon: Icons.email_outlined,
                        label: 'Email',
                        value: user.email,
                      ),
                      const Divider(height: 1, color: AppColors.border),
                      _InfoRow(
                        icon: Icons.phone_outlined,
                        label: 'Telepon',
                        value: (user.phone == null || user.phone!.isEmpty)
                            ? '-'
                            : user.phone!,
                      ),
                      const Divider(height: 1, color: AppColors.border),
                      _InfoRow(
                        icon: Icons.badge_outlined,
                        label: 'Role',
                        value: _formatRole(user.role),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Pengaturan',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      if (user.role == 'peternak') ...[
                        ProfileMenuTile(
                          icon: Icons.home_work_outlined,
                          label: 'Peternakan Saya',
                          onTap: () => context.push(AppRouter.peternakanList),
                        ),
                        const Divider(height: 1, color: AppColors.border),
                        ProfileMenuTile(
                          icon: Icons.propane_tank_outlined,
                          label: 'Kelola Silo',
                          onTap: () => context.push(AppRouter.siloList),
                        ),
                        const Divider(height: 1, color: AppColors.border),
                      ],
                      ProfileMenuTile(
                        icon: Icons.lock_outline_rounded,
                        label: 'Ubah Kata Sandi',
                        onTap: () => context.push(AppRouter.changePassword),
                      ),
                      const Divider(height: 1, color: AppColors.border),
                      ProfileMenuTile(
                        icon: Icons.logout_rounded,
                        label: 'Keluar',
                        isDestructive: true,
                        showChevron: false,
                        onTap: () => _confirmLogout(context, ref),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _formatRole(String role) => switch (role) {
    'admin' => 'Admin',
    'pakar' => 'Pakar / Mitra',
    'peternak' => 'Peternak',
    _ => role,
  };
}

class _ProfileHeader extends StatelessWidget {
  final UserEntity user;

  const _ProfileHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          ProfileAvatar(
            photoUrl: user.photoUrl,
            fallbackInitial: user.fullname.isNotEmpty ? user.fullname[0] : 'U',
            radius: 44,
          ),
          const SizedBox(height: 12),
          Text(
            user.fullname,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            user.email,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 14),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 14))),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
