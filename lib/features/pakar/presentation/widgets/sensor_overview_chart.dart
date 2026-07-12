import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/pakar_monitoring_entity.dart';

class SensorOverviewChart extends StatelessWidget {
  final PakarReadingEntity reading;

  const SensorOverviewChart({super.key, required this.reading});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _Bar(
          label: 'Suhu',
          value: reading.temperature,
          maximum: 50,
          suffix: '°C',
          color: AppColors.warning,
        ),
        const SizedBox(height: 8),
        _Bar(
          label: 'Kadar Air',
          value: reading.waterContent,
          maximum: 100,
          suffix: '%',
          color: AppColors.secondary,
        ),
        const SizedBox(height: 8),
        _Bar(
          label: 'pH',
          value: reading.ph,
          maximum: 14,
          suffix: '',
          color: AppColors.darkGreen,
        ),
        const SizedBox(height: 8),
        _Bar(
          label: 'Delta Gas',
          value: reading.deltaGas,
          maximum: 4095,
          suffix: '',
          color: AppColors.error,
        ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  final String label;
  final double value;
  final double maximum;
  final String suffix;
  final Color color;

  const _Bar({
    required this.label,
    required this.value,
    required this.maximum,
    required this.suffix,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (value / maximum).clamp(0.0, 1.0);
    return Row(
      children: [
        SizedBox(
          width: 82,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppColors.border.withValues(alpha: .55),
              color: color,
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 48,
          child: Text(
            '${value.toStringAsFixed(1)}$suffix',
            textAlign: TextAlign.end,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
