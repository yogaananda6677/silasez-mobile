import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/sensor_reading_entity.dart';

/// Satu kartu sensor di grid "Kondisi Real-time" (Suhu, Kadar Air, pH,
/// Tekanan Gas).
class SensorInfoCard extends StatelessWidget {
  final SensorReadingEntity reading;

  const SensorInfoCard({super.key, required this.reading});

  IconData get _icon => switch (reading.type) {
    SensorType.suhu => Icons.thermostat_outlined,
    SensorType.kadarAir => Icons.water_drop_outlined,
    SensorType.ph => Icons.science_outlined,
    SensorType.methane => Icons.air,
    SensorType.ammonia => Icons.blur_on,
    SensorType.co2 => Icons.cloud_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                reading.label,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                ),
              ),
              Icon(_icon, size: 18, color: AppColors.textSecondary),
            ],
          ),
          const SizedBox(height: 10),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: reading.value,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (reading.unit.isNotEmpty)
                  TextSpan(
                    text: ' ${reading.unit}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.circle, size: 6, color: AppColors.success),
                const SizedBox(width: 5),
                Text(
                  reading.status,
                  style: const TextStyle(
                    color: AppColors.success,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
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
