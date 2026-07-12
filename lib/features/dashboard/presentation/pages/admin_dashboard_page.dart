import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../admin/domain/entities/admin_overview_entity.dart';
import '../../../admin/presentation/providers/admin_notifier.dart';
import '../../../admin/presentation/widgets/admin_farm_card.dart';
import '../../../admin/presentation/widgets/approve_device_dialog.dart';
import '../../../admin/presentation/widgets/create_pakar_dialog.dart';
import '../widgets/admin_stat_card.dart';
import '../widgets/dashboard_app_bar.dart';

class AdminDashboardPage extends ConsumerWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(adminNotifierProvider);
    return Scaffold(
      appBar: const DashboardAppBar(title: 'SilaseZ Admin'),
      body: RefreshIndicator(
        onRefresh: () => ref.read(adminNotifierProvider.notifier).load(),
        child: AsyncStateView<AdminDashboardData>(
          state: state,
          onRetry: () => ref.read(adminNotifierProvider.notifier).load(),
          onSuccess: (context, data) => _AdminContent(data: data),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final created = await showCreatePakarDialog(context);
          if (created == true && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Akun pakar berhasil dibuat.')),
            );
          }
        },
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Tambah Pakar'),
      ),
    );
  }
}

class _AdminContent extends StatelessWidget {
  final AdminDashboardData data;

  const _AdminContent({required this.data});

  @override
  Widget build(BuildContext context) {
    final overview = data.overview;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 700 ? 4 : 2;
            final width =
                (constraints.maxWidth - (12 * (columns - 1))) / columns;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: width,
                  child: AdminStatCard(
                    icon: Icons.people_outline,
                    iconColor: AppColors.primary,
                    value: '${overview.totalUsers}',
                    label: 'Pengguna',
                  ),
                ),
                SizedBox(
                  width: width,
                  child: AdminStatCard(
                    icon: Icons.agriculture_outlined,
                    iconColor: AppColors.darkGreen,
                    value: '${overview.totalFarms}',
                    label: 'Peternakan',
                  ),
                ),
                SizedBox(
                  width: width,
                  child: AdminStatCard(
                    icon: Icons.propane_tank_outlined,
                    iconColor: AppColors.warning,
                    value: '${overview.totalSilos}',
                    label: 'Silo',
                  ),
                ),
                SizedBox(
                  width: width,
                  child: AdminStatCard(
                    icon: Icons.autorenew_rounded,
                    iconColor: AppColors.secondary,
                    value: '${overview.activeCycles}',
                    label: 'Sesi Aktif',
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: Text(
                'Perangkat Menunggu Approval',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            _CountBadge(count: data.pendingDevices.length),
          ],
        ),
        const SizedBox(height: 10),
        if (data.pendingDevices.isEmpty)
          const _EmptyPanel(
            icon: Icons.verified_outlined,
            message: 'Tidak ada perangkat yang menunggu approval.',
          )
        else
          for (final device in data.pendingDevices)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(child: Icon(Icons.sensors_outlined)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                device.deviceId,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${device.type} • ${device.name}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    FilledButton.tonalIcon(
                      onPressed: overview.totalSilos == 0
                          ? null
                          : () async {
                              final approved = await showApproveDeviceDialog(
                                context: context,
                                device: device,
                                farms: overview.farms,
                              );
                              if (approved == true && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Perangkat berhasil dihubungkan ke silo.',
                                    ),
                                  ),
                                );
                              }
                            },
                      icon: const Icon(Icons.link_rounded, size: 18),
                      label: const Text('Hubungkan ke Silo'),
                    ),
                  ],
                ),
              ),
            ),
        const SizedBox(height: 24),
        Text(
          'Semua Peternakan',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          'Buka kartu untuk melihat pemilik, informasi ternak, dan daftar silo.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 12),
        if (overview.farms.isEmpty)
          const _EmptyPanel(
            icon: Icons.agriculture_outlined,
            message: 'Belum ada peternakan terdaftar.',
          )
        else
          for (final farm in overview.farms) AdminFarmCard(farm: farm),
      ],
    );
  }
}

class _CountBadge extends StatelessWidget {
  final int count;
  const _CountBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: .15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$count',
        style: const TextStyle(
          color: AppColors.warning,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  final IconData icon;
  final String message;
  const _EmptyPanel({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
