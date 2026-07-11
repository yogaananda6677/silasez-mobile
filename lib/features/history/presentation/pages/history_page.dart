import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../silo/domain/entities/fermentation_cycle_entity.dart';
import '../../domain/entities/history_entity.dart';
import '../providers/history_notifier.dart';
import '../widgets/history_reading_card.dart';

class HistoryPage extends ConsumerStatefulWidget {
  const HistoryPage({super.key});

  @override
  ConsumerState<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends ConsumerState<HistoryPage> {
  int _selectedSession = 0;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(historyNotifierProvider);
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(12),
          child: Image.asset('assets/images/silaze.png'),
        ),
        title: const Text('Riwayat Fermentasi'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: () => ref.read(historyNotifierProvider.notifier).load(),
            icon: const Icon(Icons.filter_list_rounded),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(historyNotifierProvider.notifier).load(),
        child: AsyncStateView<FermentationHistoryEntity>(
          state: state,
          onRetry: () => ref.read(historyNotifierProvider.notifier).load(),
          onSuccess: _buildContent,
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    FermentationHistoryEntity history,
  ) {
    if (history.cycles.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 180),
          Icon(Icons.history_rounded, size: 52, color: AppColors.textSecondary),
          SizedBox(height: 12),
          Text('Belum ada sesi fermentasi.', textAlign: TextAlign.center),
        ],
      );
    }
    final selected = _selectedSession.clamp(0, history.cycles.length - 1);
    final cycle = history.cycles[selected];
    final readings = history.readingsFor(cycle);
    final grouped = <DateTime, List<SensorHistoryEntity>>{};
    for (final reading in readings) {
      final date = DateTime(
        reading.recordedAt.year,
        reading.recordedAt.month,
        reading.recordedAt.day,
      );
      grouped.putIfAbsent(date, () => []).add(reading);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: history.cycles.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final item = history.cycles[index];
              final active = index == selected;
              return ChoiceChip(
                selected: active,
                showCheckmark: false,
                label: Text(_sessionLabel(index, item)),
                onSelected: (_) => setState(() => _selectedSession = index),
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.white,
                labelStyle: TextStyle(
                  color: active ? AppColors.white : AppColors.textSecondary,
                ),
                side: BorderSide(
                  color: active ? AppColors.primary : AppColors.border,
                ),
                shape: const StadiumBorder(),
              );
            },
          ),
        ),
        const SizedBox(height: 18),
        if (readings.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 110),
            child: Column(
              children: [
                Icon(
                  Icons.sensors_off_outlined,
                  size: 48,
                  color: AppColors.textSecondary,
                ),
                SizedBox(height: 12),
                Text('Belum ada rekaman sensor pada sesi ini.'),
              ],
            ),
          )
        else
          for (final entry in grouped.entries) ...[
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 10, top: 2),
              child: Text(
                _dateLabel(entry.key),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            for (var i = 0; i < entry.value.length; i++)
              HistoryReadingCard(
                reading: entry.value[i],
                isLatest:
                    selected == 0 && entry.key == grouped.keys.first && i == 0,
              ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }

  String _sessionLabel(int index, FermentationCycleEntity cycle) {
    if (cycle.isRunning) return 'Sesi ${index + 1} - Aktif';
    return 'Sesi ${index + 1}';
  }

  String _dateLabel(DateTime date) {
    const days = [
      'SENIN',
      'SELASA',
      'RABU',
      'KAMIS',
      'JUMAT',
      'SABTU',
      'MINGGU',
    ];
    const months = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MEI',
      'JUN',
      'JUL',
      'AGU',
      'SEP',
      'OKT',
      'NOV',
      'DES',
    ];
    return '${days[date.weekday - 1]}, ${date.day} ${months[date.month - 1]}';
  }
}
