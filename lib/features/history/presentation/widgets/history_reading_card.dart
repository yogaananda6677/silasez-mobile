import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/history_entity.dart';

class HistoryReadingCard extends StatelessWidget {
  final SensorHistoryEntity reading;
  final bool isLatest;

  const HistoryReadingCard({
    super.key,
    required this.reading,
    required this.isLatest,
  });

  @override
  Widget build(BuildContext context) {
    final time = reading.recordedAt;
    final timeLabel =
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')} WIB';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isLatest
            ? AppColors.primary.withValues(alpha: .12)
            : AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isLatest ? AppColors.primary : AppColors.border,
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isLatest)
              Container(
                width: 4,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.horizontal(
                    left: Radius.circular(12),
                  ),
                ),
              ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Pukul $timeLabel',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const Spacer(),
                        if (isLatest)
                          const Icon(
                            Icons.check_circle_outline,
                            color: AppColors.primary,
                            size: 19,
                          ),
                      ],
                    ),
                    const SizedBox(height: 13),
                    Wrap(
                      spacing: 16,
                      runSpacing: 12,
                      children: [
                        _Metric(
                          Icons.thermostat,
                          '${_one(reading.temperature)}°C',
                        ),
                        _Metric(
                          Icons.water_drop_outlined,
                          '${_one(reading.humidity)}%',
                        ),
                        _Metric(
                          Icons.science_outlined,
                          _one(reading.ph),
                          label: 'pH',
                        ),
                        _Metric(Icons.air, _one(reading.methane), label: 'CH₄'),
                        _Metric(
                          Icons.cloud_outlined,
                          _one(reading.co2),
                          label: 'CO₂',
                        ),
                        _Metric(
                          Icons.blur_on,
                          _one(reading.ammonia),
                          label: 'NH₃',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _one(double value) => value.toStringAsFixed(1);
}

class _Metric extends StatelessWidget {
  final IconData icon;
  final String value;
  final String? label;

  const _Metric(this.icon, this.value, {this.label});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 82,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label == null ? value : '$label $value',
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
