import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../history/domain/entities/history_entity.dart';
import '../../../history/presentation/widgets/history_reading_card.dart';
import '../../../dashboard/presentation/widgets/sensor_history_chart_card.dart';
import '../../domain/entities/pakar_monitoring_entity.dart';
import '../providers/pakar_providers.dart';

class PakarSiloHistoryPage extends ConsumerWidget {
  final String farmId;
  final String farmName;
  final PakarSiloEntity silo;

  const PakarSiloHistoryPage({
    super.key,
    required this.farmId,
    required this.farmName,
    required this.silo,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(pakarFarmHistoryProvider(farmId));
    return Scaffold(
      appBar: AppBar(title: Text(silo.name)),
      body: RefreshIndicator(
        onRefresh: () async =>
            ref.refresh(pakarFarmHistoryProvider(farmId).future),
        child: history.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => ListView(
            children: [
              const SizedBox(height: 180),
              const Icon(Icons.error_outline, color: AppColors.error, size: 42),
              const SizedBox(height: 10),
              Text('$error', textAlign: TextAlign.center),
            ],
          ),
          data: (data) {
            final readings = data.sensorLogs
                .where((item) => item.siloId == silo.id)
                .toList();
            return _HistoryList(
              farmName: farmName,
              silo: silo,
              readings: readings,
            );
          },
        ),
      ),
    );
  }
}

class _HistoryList extends StatelessWidget {
  final String farmName;
  final PakarSiloEntity silo;
  final List<SensorHistoryEntity> readings;

  const _HistoryList({
    required this.farmName,
    required this.silo,
    required this.readings,
  });

  @override
  Widget build(BuildContext context) {
    final grouped = <DateTime, List<SensorHistoryEntity>>{};
    for (final item in readings) {
      final date = DateTime(
        item.recordedAt.year,
        item.recordedAt.month,
        item.recordedAt.day,
      );
      grouped.putIfAbsent(date, () => []).add(item);
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          farmName,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          '${silo.capacity} kg • Riwayat pembacaan sensor',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 18),
        SensorHistoryChartCard(
          siloId: silo.id,
          title: 'Analisis Grafik ${silo.name}',
        ),
        const SizedBox(height: 18),
        if (readings.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 90),
            child: Column(
              children: [
                Icon(
                  Icons.sensors_off_outlined,
                  size: 48,
                  color: AppColors.textSecondary,
                ),
                SizedBox(height: 10),
                Text('Belum ada riwayat sensor pada silo ini.'),
              ],
            ),
          )
        else
          for (final entry in grouped.entries) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 8, top: 6),
              child: Text(
                _date(entry.key),
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            for (var i = 0; i < entry.value.length; i++)
              HistoryReadingCard(
                reading: entry.value[i],
                isLatest: entry.key == grouped.keys.first && i == 0,
              ),
          ],
      ],
    );
  }

  static String _date(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
