import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

/// Kartu "Halo, [Nama]!" + progres fermentasi (hari ke-X/Y) di paling atas
/// Dashboard Peternak.
class FermentationProgressCard extends StatelessWidget {
  final String greetingName;
  final String siloName;
  final String peternakanName;
  final int currentDay;
  final int totalDay;

  /// Tanggal mulai/selesai + nama harinya (mis. "Senin, 7 Jul 2026").
  /// Null kalau data ini belum tersedia (seharusnya tidak terjadi
  /// selama [totalDay] > 0, tapi dibuat nullable buat jaga-jaga).
  final DateTime? startDate;
  final DateTime? endDate;
  final String? startDayName;
  final String? endDayName;
  final bool isOverdue;

  /// Ditampilkan kalau peternak punya lebih dari 1 silo, biar jelas
  /// kartu ini lagi nunjukin data silo yang mana.
  final int? totalSiloCount;
  final VoidCallback? onTapSwitchSilo;

  const FermentationProgressCard({
    super.key,
    required this.greetingName,
    required this.siloName,
    required this.peternakanName,
    required this.currentDay,
    required this.totalDay,
    this.startDate,
    this.endDate,
    this.startDayName,
    this.endDayName,
    this.isOverdue = false,
    this.totalSiloCount,
    this.onTapSwitchSilo,
  });

  static const _bulan = [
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

  String _formatDate(DateTime date, String? dayName) {
    final tanggal = '${date.day} ${_bulan[date.month - 1]} ${date.year}';
    return dayName != null ? '$dayName, $tanggal' : tanggal;
  }

  @override
  Widget build(BuildContext context) {
    final progress = totalDay == 0 ? 0.0 : currentDay / totalDay;
    final hasReachedTarget = totalDay > 0 && currentDay >= totalDay;
    final displayedDay = totalDay == 0
        ? currentDay
        : currentDay.clamp(0, totalDay);
    final showSiloSwitcher = (totalSiloCount ?? 1) > 1;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Halo, $greetingName! 👋',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  '$siloName - $peternakanName',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ),
              if (showSiloSwitcher)
                InkWell(
                  onTap: onTapSwitchSilo,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    child: Text(
                      'Ganti Silo',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                hasReachedTarget
                    ? 'Periode fermentasi selesai'
                    : 'Progres Fermentasi',
                style: const TextStyle(
                  color: AppColors.success,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              Text(
                'Hari ke-$displayedDay / $totalDay',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress.clamp(0, 1),
              minHeight: 8,
              backgroundColor: AppColors.border,
              valueColor: const AlwaysStoppedAnimation(AppColors.primary),
            ),
          ),
          if (hasReachedTarget && currentDay > totalDay) ...[
            const SizedBox(height: 9),
            Text(
              'Monitoring lanjutan aktif • Hari ke-$currentDay',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (startDate != null && endDate != null) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(
                  Icons.event_outlined,
                  size: 15,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Mulai ${_formatDate(startDate!, startDayName)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.flag_outlined,
                  size: 15,
                  color: hasReachedTarget
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    hasReachedTarget
                        ? 'Selesai ${_formatDate(endDate!, endDayName)}'
                        : 'Target selesai ${_formatDate(endDate!, endDayName)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: hasReachedTarget
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      fontWeight: hasReachedTarget
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
