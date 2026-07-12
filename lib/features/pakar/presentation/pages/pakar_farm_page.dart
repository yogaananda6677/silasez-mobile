import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../domain/entities/pakar_monitoring_entity.dart';
import '../providers/pakar_providers.dart';
import 'pakar_silo_history_page.dart';

class PakarFarmPage extends ConsumerWidget {
  final PakarFarmSummaryEntity farm;

  const PakarFarmPage({super.key, required this.farm});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(pakarFarmDetailProvider(farm.id));
    return detail.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(farm.name)),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: Text(farm.name)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('$error', textAlign: TextAlign.center),
          ),
        ),
      ),
      data: (data) {
        if (data.silos.length == 1) {
          final silo = data.silos.first;
          return PakarSiloHistoryPage(
            farmId: farm.id,
            farmName: farm.name,
            silo: silo,
          );
        }
        return Scaffold(
          appBar: AppBar(title: Text(farm.name)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Pilih Silo',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                '${farm.ownerName} • ${farm.address ?? '-'}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              if (data.silos.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 100),
                  child: Column(
                    children: [
                      Icon(
                        Icons.propane_tank_outlined,
                        size: 48,
                        color: AppColors.textSecondary,
                      ),
                      SizedBox(height: 10),
                      Text('Peternakan ini belum memiliki silo.'),
                    ],
                  ),
                )
              else
                for (final silo in data.silos)
                  Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.propane_tank_outlined),
                      ),
                      title: Text(
                        silo.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        '${silo.capacity} kg • ${_condition(silo.condition)}',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push(
                        AppRouter.pakarSiloHistory,
                        extra: (
                          farmId: farm.id,
                          farmName: farm.name,
                          silo: silo,
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }

  String _condition(String value) => switch (value) {
    'aktif' => 'Aktif',
    'perlu_perhatian' => 'Perlu perhatian',
    _ => 'Belum ada data',
  };
}
