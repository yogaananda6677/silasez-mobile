import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../auth/presentation/providers/session_notifier.dart';
import '../../../chat/domain/entities/chat_room_entity.dart';
import '../../../../core/state/request_state.dart';
import '../../domain/entities/pakar_monitoring_entity.dart';
import '../providers/pakar_providers.dart';
import '../widgets/pakar_farm_card.dart';
import '../../../dashboard/presentation/widgets/dashboard_app_bar.dart';

class PakarDashboardPage extends ConsumerWidget {
  const PakarDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final farms = ref.watch(pakarFarmsProvider);
    final session = ref.watch(sessionNotifierProvider);
    final name = switch (session) {
      RequestSuccess(:final data) => data?.fullname ?? 'Pakar',
      _ => 'Pakar',
    };
    return Scaffold(
      appBar: const DashboardAppBar(title: 'Monitoring Peternakan'),
      body: RefreshIndicator(
        onRefresh: () async => ref.refresh(pakarFarmsProvider.future),
        child: farms.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => ListView(
            children: [
              const SizedBox(height: 180),
              const Icon(Icons.error_outline, color: AppColors.error, size: 42),
              const SizedBox(height: 10),
              Text('$error', textAlign: TextAlign.center),
            ],
          ),
          data: (items) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            children: [
              Text(
                'Halo, ${name.split(' ').first}',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              const Text(
                'Pantau kondisi peternakan yang terhubung dengan konsultasimu.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 18),
              _SummaryRow(farms: items),
              const SizedBox(height: 22),
              Text(
                'Daftar Peternakan',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 80),
                  child: Column(
                    children: [
                      Icon(
                        Icons.agriculture_outlined,
                        size: 48,
                        color: AppColors.textSecondary,
                      ),
                      SizedBox(height: 10),
                      Text('Belum ada peternakan yang terhubung.'),
                    ],
                  ),
                )
              else
                for (final farm in items)
                  PakarFarmCard(
                    farm: farm,
                    onOpen: () =>
                        context.push(AppRouter.pakarFarm, extra: farm),
                    onChat: () => _openChat(context, farm),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  void _openChat(BuildContext context, PakarFarmSummaryEntity farm) {
    final room = ChatRoomEntity(
      id: farm.chatRoomId,
      peternakId: farm.ownerId,
      pakarId: null,
      title: farm.ownerName,
      isAi: false,
      isClosed: false,
      lastMessage: null,
      lastMessageAt: null,
      createdAt: DateTime.now(),
    );
    context.push(AppRouter.chatConversation, extra: room);
  }
}

class _SummaryRow extends StatelessWidget {
  final List<PakarFarmSummaryEntity> farms;
  const _SummaryRow({required this.farms});

  @override
  Widget build(BuildContext context) {
    final attention = farms
        .where((farm) => farm.condition == 'perlu_perhatian')
        .length;
    final silos = farms.fold<int>(0, (sum, farm) => sum + farm.siloCount);
    return Row(
      children: [
        Expanded(
          child: _SummaryItem(
            value: '${farms.length}',
            label: 'Peternakan',
            icon: Icons.agriculture_outlined,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SummaryItem(
            value: '$silos',
            label: 'Total Silo',
            icon: Icons.propane_tank_outlined,
            color: AppColors.darkGreen,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SummaryItem(
            value: '$attention',
            label: 'Perhatian',
            icon: Icons.warning_amber_rounded,
            color: AppColors.warning,
          ),
        ),
      ],
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;
  const _SummaryItem({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
