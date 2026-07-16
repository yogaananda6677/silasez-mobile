import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/sensor_chart_entity.dart';
import '../providers/dashboard_providers.dart';
import 'fermentation_day_tracker.dart';

enum _Metric { all, temperature, waterContent, ph, deltaGas }

class SensorHistoryChartCard extends ConsumerStatefulWidget {
  final String siloId;
  final String? fermentationCycleId;
  final String title;

  const SensorHistoryChartCard({
    super.key,
    required this.siloId,
    this.fermentationCycleId,
    this.title = 'Grafik Fermentasi',
  });

  @override
  ConsumerState<SensorHistoryChartCard> createState() =>
      _SensorHistoryChartCardState();
}

class _SensorHistoryChartCardState
    extends ConsumerState<SensorHistoryChartCard> {
  static const _windowSize = 7;
  int _dayFrom = 1;
  int _dayTo = 21;
  int? _selectedDay;
  _Metric _metric = _Metric.all;
  SensorChartEntity? _lastData;

  @override
  void didUpdateWidget(covariant SensorHistoryChartCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.siloId != widget.siloId ||
        oldWidget.fermentationCycleId != widget.fermentationCycleId) {
      _lastData = null;
      _selectedDay = null;
      _dayFrom = 1;
      _dayTo = 21;
    }
  }

  SensorChartQuery get _query => (
    siloId: widget.siloId,
    dayFrom: _dayFrom,
    dayTo: _dayTo,
    selectedDay: _selectedDay,
    fermentationCycleId: widget.fermentationCycleId,
  );

  void _selectDay(int day) {
    final windowStart = ((day - 1) ~/ _windowSize) * _windowSize + 1;
    setState(() {
      _selectedDay = day;
      _dayFrom = windowStart;
      _dayTo = math.min(windowStart + _windowSize - 1, 21);
    });
  }

  void _showAllDays() {
    setState(() {
      _selectedDay = null;
      _dayFrom = 1;
      _dayTo = 21;
    });
  }

  @override
  Widget build(BuildContext context) {
    final chart = ref.watch(sensorChartProvider(_query));
    final freshData = chart.asData?.value;
    if (freshData != null) _lastData = freshData;
    final displayData = freshData ?? (chart.isLoading ? _lastData : null);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: displayData != null
          ? Stack(
              children: [
                _buildChartContent(context, displayData),
                if (chart.isLoading)
                  const Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: LinearProgressIndicator(minHeight: 2),
                  ),
              ],
            )
          : chart.when(
              loading: () => const SizedBox(
                height: 220,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => _ChartError(
                message: '$error',
                onRetry: () => ref.invalidate(sensorChartProvider(_query)),
              ),
              data: (data) => _buildChartContent(context, data),
            ),
    );
  }

  Widget _buildChartContent(BuildContext context, SensorChartEntity data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.title,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            IconButton(
              tooltip: 'Muat ulang',
              onPressed: () => ref.invalidate(sensorChartProvider(_query)),
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        const Text(
          'Pilih parameter dan tekan hari untuk melihat detail pembacaan.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: _Metric.values.map((metric) {
            return ChoiceChip(
              label: Text(_metricLabel(metric)),
              selected: _metric == metric,
              onSelected: (_) => setState(() => _metric = metric),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Icon(
              Icons.calendar_view_month_outlined,
              size: 18,
              color: AppColors.primary,
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                _selectedDay == null
                    ? 'Semua Hari • 1–21'
                    : 'Hari $_dayFrom–$_dayTo • Hari $_selectedDay dipilih',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            if (_selectedDay != null)
              TextButton(
                onPressed: _showAllDays,
                child: const Text('Lihat 1–21'),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (data.points.isEmpty)
          const SizedBox(height: 190, child: _EmptyChart())
        else if (_metric == _Metric.all)
          _CombinedMetricsChart(
            points: data.points,
            dayFrom: data.dayFrom,
            dayTo: data.dayTo,
          )
        else
          SizedBox(
            height: 210,
            child: CustomPaint(
              painter: _LineChartPainter(
                points: data.points,
                metric: _metric,
                dayFrom: data.dayFrom,
                dayTo: data.dayTo,
              ),
              child: const SizedBox.expand(),
            ),
          ),
        const SizedBox(height: 12),
        FermentationDayTracker(
          currentDay: data.currentDay.clamp(1, 21),
          totalDay: 21,
          selectedDay: _selectedDay,
          onDayTap: _selectDay,
        ),
        const SizedBox(height: 14),
        _AnalysisPanel(analysis: data.analysis, metric: _metric),
        if (data.selectedDay != null) ...[
          const SizedBox(height: 14),
          _SelectedDayPanel(
            day: data.selectedDay!,
            readings: data.selectedDayReadings,
          ),
        ],
      ],
    );
  }

  static String _metricLabel(_Metric metric) => switch (metric) {
    _Metric.all => 'Semua',
    _Metric.temperature => 'Suhu',
    _Metric.waterContent => 'Kadar Air',
    _Metric.ph => 'pH',
    _Metric.deltaGas => 'Delta Gas',
  };
}

class _CombinedMetricsChart extends StatelessWidget {
  final List<SensorChartPointEntity> points;
  final int dayFrom;
  final int dayTo;

  const _CombinedMetricsChart({
    required this.points,
    required this.dayFrom,
    required this.dayTo,
  });

  static const _metrics = [
    _Metric.temperature,
    _Metric.waterContent,
    _Metric.ph,
    _Metric.deltaGas,
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('combined-metrics-chart'),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 7,
            children: [
              for (final metric in _metrics)
                _LegendItem(
                  color: _metricColor(metric),
                  label: _metricTitle(metric),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 220,
            child: CustomPaint(
              painter: _CombinedLineChartPainter(
                points: points,
                dayFrom: dayFrom,
                dayTo: dayTo,
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }

  static String _metricTitle(_Metric metric) => switch (metric) {
    _Metric.temperature => 'Suhu',
    _Metric.waterContent => 'Kadar Air',
    _Metric.ph => 'pH',
    _Metric.deltaGas => 'Delta Gas',
    _Metric.all => 'Semua',
  };

  static Color _metricColor(_Metric metric) => switch (metric) {
    _Metric.temperature => AppColors.warning,
    _Metric.waterContent => AppColors.secondary,
    _Metric.ph => AppColors.darkGreen,
    _Metric.deltaGas => AppColors.error,
    _Metric.all => AppColors.primary,
  };
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _CombinedLineChartPainter extends CustomPainter {
  final List<SensorChartPointEntity> points;
  final int dayFrom;
  final int dayTo;

  const _CombinedLineChartPainter({
    required this.points,
    required this.dayFrom,
    required this.dayTo,
  });

  static const _metrics = [
    _Metric.temperature,
    _Metric.waterContent,
    _Metric.ph,
    _Metric.deltaGas,
  ];

  double _value(SensorChartPointEntity point, _Metric metric) =>
      switch (metric) {
        _Metric.temperature => point.temperatureAvg,
        _Metric.waterContent => point.waterContentAvg,
        _Metric.ph => point.phAvg,
        _Metric.deltaGas => point.deltaGasAvg,
        _Metric.all => point.temperatureAvg,
      };

  Color _color(_Metric metric) => switch (metric) {
    _Metric.temperature => AppColors.warning,
    _Metric.waterContent => AppColors.secondary,
    _Metric.ph => AppColors.darkGreen,
    _Metric.deltaGas => AppColors.error,
    _Metric.all => AppColors.primary,
  };

  @override
  void paint(Canvas canvas, Size size) {
    const left = 10.0;
    const right = 10.0;
    const top = 10.0;
    const bottom = 26.0;
    final width = size.width - left - right;
    final height = size.height - top - bottom;
    final labelPainter = TextPainter(textDirection: TextDirection.ltr);
    final gridPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;

    for (var i = 0; i <= 4; i++) {
      final y = top + height * i / 4;
      canvas.drawLine(Offset(left, y), Offset(left + width, y), gridPaint);
    }

    double xFor(int day) {
      final ratio = dayTo == dayFrom ? .5 : (day - dayFrom) / (dayTo - dayFrom);
      return left + width * ratio;
    }

    for (final metric in _metrics) {
      final values = points.map((point) => _value(point, metric)).toList();
      var minimum = values.reduce(math.min);
      var maximum = values.reduce(math.max);
      if ((maximum - minimum).abs() < .001) {
        minimum -= 1;
        maximum += 1;
      }

      double yFor(SensorChartPointEntity point) {
        final normalized =
            (_value(point, metric) - minimum) / (maximum - minimum);
        return top + height * (1 - normalized);
      }

      final path = Path();
      for (var index = 0; index < points.length; index++) {
        final point = points[index];
        final offset = Offset(xFor(point.day), yFor(point));
        if (index == 0) {
          path.moveTo(offset.dx, offset.dy);
        } else {
          path.lineTo(offset.dx, offset.dy);
        }
      }
      final color = _color(metric);
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..strokeWidth = 2.4
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      for (final point in points) {
        canvas.drawCircle(
          Offset(xFor(point.day), yFor(point)),
          2.5,
          Paint()..color = color,
        );
      }
    }

    for (final point in points) {
      final fullRangeLastDay = dayFrom == 1 && dayTo == 21 && point.day == 21;
      final showLabel =
          !fullRangeLastDay &&
          (points.length <= 7 ||
              point.day == dayFrom ||
              point.day == dayTo ||
              point.day % 5 == 0);
      if (!showLabel) continue;
      labelPainter.text = TextSpan(
        text: 'H${point.day}',
        style: const TextStyle(fontSize: 9, color: AppColors.textSecondary),
      );
      labelPainter.layout();
      labelPainter.paint(
        canvas,
        Offset(xFor(point.day) - labelPainter.width / 2, top + height + 7),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CombinedLineChartPainter oldDelegate) =>
      oldDelegate.points != points ||
      oldDelegate.dayFrom != dayFrom ||
      oldDelegate.dayTo != dayTo;
}

class _LineChartPainter extends CustomPainter {
  final List<SensorChartPointEntity> points;
  final _Metric metric;
  final int dayFrom;
  final int dayTo;

  const _LineChartPainter({
    required this.points,
    required this.metric,
    required this.dayFrom,
    required this.dayTo,
  });

  double _value(SensorChartPointEntity point) => switch (metric) {
    _Metric.all => point.temperatureAvg,
    _Metric.temperature => point.temperatureAvg,
    _Metric.waterContent => point.waterContentAvg,
    _Metric.ph => point.phAvg,
    _Metric.deltaGas => point.deltaGasAvg,
  };

  Color get _color => switch (metric) {
    _Metric.all => AppColors.primary,
    _Metric.temperature => AppColors.warning,
    _Metric.waterContent => AppColors.secondary,
    _Metric.ph => AppColors.darkGreen,
    _Metric.deltaGas => AppColors.error,
  };

  @override
  void paint(Canvas canvas, Size size) {
    const left = 42.0;
    const right = 10.0;
    const top = 12.0;
    const bottom = 28.0;
    final width = size.width - left - right;
    final height = size.height - top - bottom;
    final values = points.map(_value).toList();
    var minValue = values.reduce(math.min);
    var maxValue = values.reduce(math.max);
    if ((maxValue - minValue).abs() < 0.001) {
      minValue -= 1;
      maxValue += 1;
    }
    final padding = (maxValue - minValue) * .12;
    minValue -= padding;
    maxValue += padding;

    final gridPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    final labelPainter = TextPainter(textDirection: TextDirection.ltr);
    for (var i = 0; i <= 3; i++) {
      final y = top + height * i / 3;
      canvas.drawLine(Offset(left, y), Offset(left + width, y), gridPaint);
      final value = maxValue - (maxValue - minValue) * i / 3;
      labelPainter.text = TextSpan(
        text: value.toStringAsFixed(metric == _Metric.ph ? 1 : 0),
        style: const TextStyle(fontSize: 9, color: AppColors.textSecondary),
      );
      labelPainter.layout();
      labelPainter.paint(canvas, Offset(2, y - labelPainter.height / 2));
    }

    Offset offset(SensorChartPointEntity point) {
      final xRatio = dayTo == dayFrom
          ? .5
          : (point.day - dayFrom) / (dayTo - dayFrom);
      final yRatio = (maxValue - _value(point)) / (maxValue - minValue);
      return Offset(left + width * xRatio, top + height * yRatio);
    }

    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final current = offset(points[i]);
      if (i == 0) {
        path.moveTo(current.dx, current.dy);
      } else {
        path.lineTo(current.dx, current.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = _color
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    for (final point in points) {
      final current = offset(point);
      canvas.drawCircle(current, 3.5, Paint()..color = _color);
      final fullRangeLastDay = dayFrom == 1 && dayTo == 21 && point.day == 21;
      final showLabel =
          !fullRangeLastDay &&
          (points.length <= 7 ||
              point.day == dayFrom ||
              point.day == dayTo ||
              point.day % 5 == 0);
      if (showLabel) {
        labelPainter.text = TextSpan(
          text: 'H${point.day}',
          style: const TextStyle(fontSize: 9, color: AppColors.textSecondary),
        );
        labelPainter.layout();
        labelPainter.paint(
          canvas,
          Offset(current.dx - labelPainter.width / 2, top + height + 6),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) =>
      oldDelegate.points != points ||
      oldDelegate.metric != metric ||
      oldDelegate.dayFrom != dayFrom ||
      oldDelegate.dayTo != dayTo;
}

class _AnalysisPanel extends StatelessWidget {
  final SensorChartAnalysisEntity analysis;
  final _Metric metric;

  const _AnalysisPanel({required this.analysis, required this.metric});

  @override
  Widget build(BuildContext context) {
    final attention = analysis.status == 'perlu_perhatian';
    final trend = switch (metric) {
      _Metric.all => null,
      _Metric.temperature => analysis.temperatureTrend,
      _Metric.waterContent => analysis.waterContentTrend,
      _Metric.ph => analysis.phTrend,
      _Metric.deltaGas => analysis.deltaGasTrend,
    };
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: (attention ? AppColors.warning : AppColors.primary).withValues(
          alpha: .08,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                attention
                    ? Icons.warning_amber_rounded
                    : Icons.analytics_outlined,
                color: attention ? AppColors.warning : AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  metric == _Metric.all
                      ? 'Analisis keseluruhan'
                      : 'Analisis • Tren ${_trendLabel(trend!)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(analysis.summary, style: const TextStyle(fontSize: 12)),
          if (analysis.suggestions.isNotEmpty) ...[
            const SizedBox(height: 7),
            for (final suggestion in analysis.suggestions)
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text(
                  '• $suggestion',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
          ],
        ],
      ),
    );
  }

  static String _trendLabel(String value) => switch (value) {
    'naik' => 'naik',
    'turun' => 'turun',
    'stabil' => 'stabil',
    _ => 'belum cukup data',
  };
}

class _SelectedDayPanel extends StatelessWidget {
  final int day;
  final List<SensorChartReadingEntity> readings;

  const _SelectedDayPanel({required this.day, required this.readings});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pembacaan Hari ke-$day',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (readings.isEmpty)
          const Text(
            'Belum ada pembacaan pada hari ini.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          )
        else
          for (final reading in readings)
            Container(
              margin: const EdgeInsets.only(bottom: 7),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${reading.sensorName} • ${_time(reading.recordedAt)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${reading.temperature.toStringAsFixed(1)}°C  •  '
                    '${reading.waterContent.toStringAsFixed(1)}%  •  '
                    'pH ${reading.ph.toStringAsFixed(1)}  •  '
                    'Gas ${reading.deltaGas.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (reading.classification != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        reading.classification!,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
      ],
    );
  }

  static String _time(DateTime value) =>
      '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
}

class _EmptyChart extends StatelessWidget {
  const _EmptyChart();

  @override
  Widget build(BuildContext context) => const Center(
    child: Text(
      'Belum ada data pada rentang hari ini.',
      style: TextStyle(color: AppColors.textSecondary),
    ),
  );
}

class _ChartError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ChartError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: Column(
      children: [
        const Icon(Icons.error_outline, color: AppColors.error),
        const SizedBox(height: 8),
        Text(message, textAlign: TextAlign.center),
        TextButton(onPressed: onRetry, child: const Text('Coba lagi')),
      ],
    ),
  );
}
