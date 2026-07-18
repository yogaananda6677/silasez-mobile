import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/state/request_state.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../auth/presentation/providers/session_notifier.dart';
import '../../domain/entities/fermentation_summary_entity.dart';
import '../providers/peternak_dashboard_notifier.dart';
import '../widgets/dashboard_app_bar.dart';
import '../widgets/fermentation_empty_state_card.dart';
import '../widgets/fermentation_progress_card.dart';
import '../widgets/finish_fermentation_dialog.dart';
import '../widgets/sensor_info_card.dart';
import '../widgets/sensor_history_chart_card.dart';
import '../widgets/silo_switcher_sheet.dart';
import '../widgets/start_fermentation_sheet.dart';
import '../widgets/status_banner_card.dart';

/// Dashboard untuk role `peternak` (& `pakar`), sesuai desain referensi
/// "Halo, Wildan!".
class PeternakDashboardPage extends ConsumerStatefulWidget {
  const PeternakDashboardPage({super.key});

  @override
  ConsumerState<PeternakDashboardPage> createState() =>
      _PeternakDashboardPageState();
}

class _PeternakDashboardPageState extends ConsumerState<PeternakDashboardPage> {
  Timer? _sensorPollingTimer;

  @override
  void initState() {
    super.initState();
    _sensorPollingTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) {
        ref.read(peternakDashboardNotifierProvider.notifier).refreshSilently();
      }
    });
  }

  @override
  void dispose() {
    _sensorPollingTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(peternakDashboardNotifierProvider);
    final sessionState = ref.watch(sessionNotifierProvider);

    final userFullname = switch (sessionState) {
      RequestSuccess(:final data) => data?.fullname ?? 'Pengguna',
      _ => 'Pengguna',
    };
    final firstName = userFullname.split(' ').first;

    return Scaffold(
      appBar: DashboardAppBar(title: 'SilaseZ'),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(peternakDashboardNotifierProvider.notifier).refresh(),
        child: AsyncStateView<FermentationSummaryEntity>(
          state: state,
          onRetry: () =>
              ref.read(peternakDashboardNotifierProvider.notifier).load(),
          onSuccess: (context, summary) {
            // Peternak belum punya silo sama sekali — dorong langsung ke
            // form Mulai Fermentasi (yang juga bisa bikin silo pertama).
            if (summary.selectedSiloId == null) {
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'Halo, $firstName! 👋',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FermentationEmptyStateCard(
                    siloName: summary.peternakanName,
                    onStart: () => showStartFermentationSheet(
                      context: context,
                      peternakanId: summary.peternakanId,
                      silos: summary.allSilos,
                    ),
                  ),
                ],
              );
            }

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (summary.isMonitoringPhase)
                  Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.monitor_heart_outlined),
                      ),
                      title: Text('${summary.siloName} • Fase Monitoring'),
                      subtitle: const Text(
                        'Periode fermentasi 21 hari telah selesai. Data sensor tetap dipantau tanpa output klasifikasi.',
                      ),
                    ),
                  )
                else
                  FermentationProgressCard(
                    greetingName: firstName,
                    siloName: summary.siloName,
                    peternakanName: summary.peternakanName,
                    currentDay: summary.currentDay,
                    totalDay: summary.totalDay,
                    startDate: summary.startDate,
                    endDate: summary.endDate,
                    startDayName: summary.startDayName,
                    endDayName: summary.endDayName,
                    isOverdue: summary.isOverdue,
                    totalSiloCount: summary.allSilos.length,
                    onTapSwitchSilo: () => showSiloSwitcherSheet(
                      context: context,
                      peternakanId: summary.peternakanId,
                      silos: summary.allSilos,
                    ),
                  ),
                const SizedBox(height: 16),
                if (summary.hasActiveFermentation) ...[
                  StatusBannerCard(
                    statusText: summary.fermentationStatus,
                    isLive: summary.isLiveMonitoringActive,
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => showFinishFermentationDialog(
                        context: context,
                        cycleId: summary.cycleId!,
                      ),
                      icon: const Icon(Icons.flag_outlined, size: 18),
                      label: const Text('Tutup Siklus Fermentasi'),
                    ),
                  ),
                ] else if (summary.isMonitoringPhase) ...[
                  StatusBannerCard(
                    statusText: summary.fermentationStatus,
                    isLive: summary.isLiveMonitoringActive,
                  ),
                ] else ...[
                  FermentationEmptyStateCard(
                    siloName: summary.siloName,
                    onStart: () => showStartFermentationSheet(
                      context: context,
                      peternakanId: summary.peternakanId,
                      silos: summary.allSilos,
                      preselectedSiloId: summary.selectedSiloId,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Kondisi Real-time',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.refresh,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: () => ref
                          .read(peternakDashboardNotifierProvider.notifier)
                          .refresh(),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (summary.sensors.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.sensors_off_outlined,
                          color: AppColors.textSecondary,
                          size: 36,
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Belum ada pembacaan sensor untuk silo ini.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  )
                else
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.25,
                    children: summary.sensors
                        .map((reading) => SensorInfoCard(reading: reading))
                        .toList(),
                  ),
                if (summary.hasActiveFermentation) ...[
                  const SizedBox(height: 16),
                  SensorHistoryChartCard(
                    siloId: summary.selectedSiloId!,
                    fermentationCycleId: summary.cycleId,
                    title: 'Grafik Fermentasi ${summary.siloName}',
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
