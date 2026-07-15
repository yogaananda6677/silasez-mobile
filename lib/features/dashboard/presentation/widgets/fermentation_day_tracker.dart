import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

/// Grid lingkaran "Hari Fermentasi" (1..totalDay), hari yang sudah lewat
/// diisi hijau, hari sekarang diberi ring, sisanya abu-abu.
class FermentationDayTracker extends StatelessWidget {
  final int currentDay;
  final int totalDay;
  final int? selectedDay;
  final ValueChanged<int>? onDayTap;

  const FermentationDayTracker({
    super.key,
    required this.currentDay,
    required this.totalDay,
    this.selectedDay,
    this.onDayTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hari Fermentasi',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: List.generate(totalDay, (index) {
              final day = index + 1;
              return _DayCircle(
                day: day,
                isDone: day < currentDay,
                isCurrent: day == currentDay,
                isSelected: day == selectedDay,
                onTap: onDayTap == null ? null : () => onDayTap!(day),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _DayCircle extends StatelessWidget {
  final int day;
  final bool isDone;
  final bool isCurrent;
  final bool isSelected;
  final VoidCallback? onTap;

  const _DayCircle({
    required this.day,
    required this.isDone,
    required this.isCurrent,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isActive = isDone || isCurrent;

    final circle = InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isSelected
              ? AppColors.darkGreen
              : isActive
              ? AppColors.primary
              : AppColors.background,
          border: isActive || isSelected
              ? null
              : Border.all(color: AppColors.border),
        ),
        alignment: Alignment.center,
        child: Text(
          '$day',
          style: TextStyle(
            color: isActive || isSelected
                ? AppColors.white
                : AppColors.textSecondary,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );

    if (!isCurrent) return circle;

    // Hari saat ini diberi ring tambahan supaya menonjol dari hari yang
    // sudah lewat (sama-sama hijau, tapi hari ini punya highlight).
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primary, width: 1.5),
      ),
      child: circle,
    );
  }
}
