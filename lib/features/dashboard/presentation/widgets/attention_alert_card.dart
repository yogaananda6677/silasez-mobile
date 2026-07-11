import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

/// Kartu peringatan merah "Perlu Perhatian" di Dashboard Admin.
class AttentionAlertCard extends StatelessWidget {
  final int count;

  const AttentionAlertCard({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.errorBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColors.error),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$count',
                style: const TextStyle(
                  color: AppColors.error,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'Perlu Perhatian',
                style: TextStyle(color: AppColors.error, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
