import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/state/request_state.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../auth/presentation/providers/session_notifier.dart';
import '../../domain/entities/admin_summary_entity.dart';
import '../providers/admin_dashboard_notifier.dart';
import '../widgets/activity_timeline_tile.dart';
import '../widgets/admin_stat_card.dart';
import '../widgets/attention_alert_card.dart';
import '../widgets/dashboard_app_bar.dart';
import '../widgets/user_status_tile.dart';

/// Dashboard untuk role `admin`, sesuai desain referensi ringkasan
/// pengguna & aktivitas lintas peternakan.
class AdminDashboardPage extends ConsumerWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(adminDashboardNotifierProvider);
    final sessionState = ref.watch(sessionNotifierProvider);

    final userFullname = switch (sessionState) {
      RequestSuccess(:final data) => data?.fullname ?? 'Admin',
      _ => 'Admin',
    };

    return Scaffold(
      appBar: DashboardAppBar(
        title: 'SilaseZ Admin',
        avatarInitial: userFullname.isNotEmpty ? userFullname[0] : 'A',
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(adminDashboardNotifierProvider.notifier).refresh(),
        child: AsyncStateView<AdminSummaryEntity>(
          state: state,
          onRetry: () =>
              ref.read(adminDashboardNotifierProvider.notifier).load(),
          onSuccess: (context, summary) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: AdminStatCard(
                        icon: Icons.people_outline,
                        iconColor: AppColors.textSecondary,
                        value: '${summary.totalUsers}',
                        label: 'Total Pengguna',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AdminStatCard(
                        icon: Icons.bolt_outlined,
                        iconColor: AppColors.warning,
                        value: '${summary.activeSessions}',
                        label: 'Sesi Aktif',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AttentionAlertCard(count: summary.needsAttentionCount),
                const SizedBox(height: 20),
                Text(
                  'Status Pengguna',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                ...summary.userStatuses.map(
                  (u) => UserStatusTile(
                    name: u.name,
                    statusLabel: u.statusLabel,
                    level: u.level,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Aktivitas Terbaru',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                for (int i = 0; i < summary.recentActivities.length; i++)
                  ActivityTimelineTile(
                    activity: summary.recentActivities[i],
                    isLast: i == summary.recentActivities.length - 1,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
