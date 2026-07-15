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
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _Metric(
                          Icons.thermostat,
                          '${_one(reading.temperature)}°C',
                        ),
                        _Metric(
                          Icons.water_drop_outlined,
                          '${_one(reading.waterContent)}%',
                        ),
                        _Metric(
                          Icons.science_outlined,
                          _one(reading.ph),
                          label: 'pH',
                        ),
                        _Metric(
                          Icons.air,
                          _gas(reading.deltaGas),
                          label: 'Δ Gas',
                        ),
                      ],
                    ),
                    const SizedBox(height: 13),
                    _ClassificationBadge(
                      classification: reading.classification,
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

  String _gas(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);
}

class _Metric extends StatelessWidget {
  final IconData icon;
  final String value;
  final String? label;

  const _Metric(this.icon, this.value, {this.label});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 132,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              label == null ? value : '$label $value',
              maxLines: 1,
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

class _ClassificationBadge extends StatelessWidget {
  final String? classification;

  const _ClassificationBadge({required this.classification});

  @override
  Widget build(BuildContext context) {
    final output = classification?.trim();
    final hasOutput = output != null && output.isNotEmpty;
    final normalized = output?.toLowerCase() ?? '';
    final needsAttention =
        normalized.contains('waspada') || normalized.contains('gagal');
    final color = needsAttention ? AppColors.warning : AppColors.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            needsAttention
                ? Icons.warning_amber_rounded
                : Icons.fact_check_outlined,
            size: 15,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            'Output: ${hasOutput ? output : 'Monitoring'}',
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
