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
  static const _pageSize = 10;
  int _selectedSession = 0;
  int _currentPage = 0;
  _HistoryPhaseFilter _phaseFilter = _HistoryPhaseFilter.all;
  _HistoryDateFilter _dateFilter = _HistoryDateFilter.all;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(historyNotifierProvider);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Riwayat Fermentasi'),
        actions: [
          IconButton(
            tooltip: 'Filter riwayat',
            onPressed: _showFilterSheet,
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
    final readings = history.readingsFor(cycle).where(_matchesFilter).toList();
    final totalPages = readings.isEmpty
        ? 1
        : (readings.length / _pageSize).ceil();
    final page = _currentPage.clamp(0, totalPages - 1);
    final pageStart = page * _pageSize;
    final pageReadings = readings.skip(pageStart).take(_pageSize).toList();
    final grouped = <DateTime, List<SensorHistoryEntity>>{};
    for (final reading in pageReadings) {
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
                onSelected: (_) => setState(() {
                  _selectedSession = index;
                  _currentPage = 0;
                }),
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
        _ActiveFilterBar(
          phaseLabel: _phaseFilter.label,
          dateLabel: _dateFilter.label,
          resultCount: readings.length,
          onTap: _showFilterSheet,
        ),
        const SizedBox(height: 14),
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
        if (readings.isNotEmpty) ...[
          const SizedBox(height: 4),
          _PaginationControls(
            currentPage: page,
            totalPages: totalPages,
            totalItems: readings.length,
            onPrevious: page == 0
                ? null
                : () => setState(() => _currentPage = page - 1),
            onNext: page >= totalPages - 1
                ? null
                : () => setState(() => _currentPage = page + 1),
          ),
        ],
      ],
    );
  }

  bool _matchesFilter(SensorHistoryEntity reading) {
    final phaseMatches = switch (_phaseFilter) {
      _HistoryPhaseFilter.all => true,
      _HistoryPhaseFilter.fermentation => reading.phase == 'fermentation',
      _HistoryPhaseFilter.monitoring => reading.phase == 'monitoring',
    };
    if (!phaseMatches) return false;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final readingDate = DateTime(
      reading.recordedAt.year,
      reading.recordedAt.month,
      reading.recordedAt.day,
    );
    return switch (_dateFilter) {
      _HistoryDateFilter.all => true,
      _HistoryDateFilter.today => readingDate == today,
      _HistoryDateFilter.lastSevenDays =>
        !readingDate.isBefore(today.subtract(const Duration(days: 6))) &&
            !readingDate.isAfter(today),
    };
  }

  Future<void> _showFilterSheet() async {
    var selectedPhase = _phaseFilter;
    var selectedDate = _dateFilter;
    final result =
        await showModalBottomSheet<(_HistoryPhaseFilter, _HistoryDateFilter)>(
          context: context,
          showDragHandle: true,
          builder: (context) => StatefulBuilder(
            builder: (context, setSheetState) => SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Filter Riwayat',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Fase',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: _HistoryPhaseFilter.values
                          .map(
                            (item) => ChoiceChip(
                              label: Text(item.label),
                              selected: selectedPhase == item,
                              onSelected: (_) =>
                                  setSheetState(() => selectedPhase = item),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Rentang waktu',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: _HistoryDateFilter.values
                          .map(
                            (item) => ChoiceChip(
                              label: Text(item.label),
                              selected: selectedDate == item,
                              onSelected: (_) =>
                                  setSheetState(() => selectedDate = item),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(context, (
                          selectedPhase,
                          selectedDate,
                        )),
                        child: const Text('Terapkan Filter'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
    if (result == null || !mounted) return;
    setState(() {
      _phaseFilter = result.$1;
      _dateFilter = result.$2;
      _currentPage = 0;
    });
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

enum _HistoryPhaseFilter { all, fermentation, monitoring }

extension on _HistoryPhaseFilter {
  String get label => switch (this) {
    _HistoryPhaseFilter.all => 'Semua fase',
    _HistoryPhaseFilter.fermentation => 'Fermentasi',
    _HistoryPhaseFilter.monitoring => 'Monitoring',
  };
}

enum _HistoryDateFilter { all, today, lastSevenDays }

extension on _HistoryDateFilter {
  String get label => switch (this) {
    _HistoryDateFilter.all => 'Semua waktu',
    _HistoryDateFilter.today => 'Hari ini',
    _HistoryDateFilter.lastSevenDays => '7 hari terakhir',
  };
}

class _ActiveFilterBar extends StatelessWidget {
  final String phaseLabel;
  final String dateLabel;
  final int resultCount;
  final VoidCallback onTap;

  const _ActiveFilterBar({
    required this.phaseLabel,
    required this.dateLabel,
    required this.resultCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: .08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.filter_alt_outlined,
              size: 18,
              color: AppColors.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '$phaseLabel • $dateLabel',
                style: const TextStyle(fontSize: 12),
              ),
            ),
            Text(
              '$resultCount data',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaginationControls extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  const _PaginationControls({
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Halaman sebelumnya',
          onPressed: onPrevious,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Expanded(
          child: Text(
            'Halaman ${currentPage + 1} dari $totalPages • $totalItems data',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Halaman berikutnya',
          onPressed: onNext,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}
