import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/pakar_monitoring_entity.dart';
import 'sensor_overview_chart.dart';

class PakarFarmCard extends StatelessWidget {
  final PakarFarmSummaryEntity farm;
  final VoidCallback onOpen;
  final VoidCallback onChat;

  const PakarFarmCard({
    super.key,
    required this.farm,
    required this.onOpen,
    required this.onChat,
  });

  @override
  Widget build(BuildContext context) {
    final needsAttention = farm.condition == 'perlu_perhatian';
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor:
                      (needsAttention ? AppColors.warning : AppColors.primary)
                          .withValues(alpha: .14),
                  child: Icon(
                    Icons.agriculture_outlined,
                    color: needsAttention
                        ? AppColors.warning
                        : AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        farm.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${farm.ownerName} • ${farm.siloCount} silo',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                _ConditionBadge(condition: farm.condition),
              ],
            ),
            const SizedBox(height: 14),
            if (farm.latestReading == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Icon(
                      Icons.sensors_off_outlined,
                      color: AppColors.textSecondary,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Belum ada pembacaan sensor.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              )
            else
              SensorOverviewChart(reading: farm.latestReading!),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onChat,
                    icon: const Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 18,
                    ),
                    label: const Text('Chat'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onOpen,
                    icon: const Icon(Icons.monitor_heart_outlined, size: 18),
                    label: const Text('Monitoring'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ConditionBadge extends StatelessWidget {
  final String condition;
  const _ConditionBadge({required this.condition});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (condition) {
      'perlu_perhatian' => ('Perhatian', AppColors.warning),
      'aktif' => ('Aktif', AppColors.success),
      _ => ('Belum ada data', AppColors.textSecondary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
