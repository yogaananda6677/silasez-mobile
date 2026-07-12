import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/admin_overview_entity.dart';

class AdminFarmCard extends StatelessWidget {
  final AdminFarmEntity farm;

  const AdminFarmCard({super.key, required this.farm});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: const CircleAvatar(
          backgroundColor: AppColors.primary,
          child: Icon(Icons.agriculture_outlined, color: AppColors.white),
        ),
        title: Text(
          farm.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${farm.ownerName} • ${farm.silos.length} silo',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(),
          _Info(label: 'Pemilik', value: farm.ownerEmail),
          _Info(
            label: 'Alamat',
            value: farm.address?.isNotEmpty == true ? farm.address! : '-',
          ),
          _Info(
            label: 'Ternak',
            value: '${farm.livestockType} (${farm.livestockCount})',
          ),
          _Info(label: 'Pakan', value: farm.feedType),
          const SizedBox(height: 12),
          Text(
            'Daftar Silo',
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (farm.silos.isEmpty)
            const Text(
              'Belum ada silo.',
              style: TextStyle(color: AppColors.textSecondary),
            )
          else
            for (final silo in farm.silos)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.propane_tank_outlined,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                silo.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${silo.capacity} kg • ${silo.sensorCount} sensor • ${silo.activeCycleCount} sesi aktif',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _StatusBadge(active: silo.status == 'active'),
                          _SensorBadge(count: silo.sensorCount),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  final String label;
  final String value;

  const _Info({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 75,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool active;

  const _StatusBadge({required this.active});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: (active ? AppColors.success : AppColors.warning).withValues(
          alpha: .12,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        active ? 'Aktif' : 'Nonaktif',
        style: TextStyle(
          fontSize: 10,
          color: active ? AppColors.success : AppColors.warning,
        ),
      ),
    );
  }
}

class _SensorBadge extends StatelessWidget {
  final int count;

  const _SensorBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    final connected = count > 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: (connected ? AppColors.warning : AppColors.textSecondary)
            .withValues(alpha: .12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            connected ? Icons.link_rounded : Icons.link_off_rounded,
            size: 13,
            color: connected ? AppColors.warning : AppColors.textSecondary,
          ),
          const SizedBox(width: 4),
          Text(
            connected ? '$count device terhubung' : 'Belum ada device',
            style: TextStyle(
              fontSize: 10,
              color: connected ? AppColors.warning : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
