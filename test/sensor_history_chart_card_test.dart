import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:silasez_mobile/features/dashboard/domain/entities/sensor_chart_entity.dart';
import 'package:silasez_mobile/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:silasez_mobile/features/dashboard/presentation/widgets/sensor_history_chart_card.dart';

void main() {
  testWidgets('timeline grafik dapat memilih hari ke-3', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sensorChartProvider.overrideWith((ref, query) async {
            return _fixture(
              selectedDay: query.selectedDay,
              dayFrom: query.dayFrom,
              dayTo: query.dayTo,
            );
          }),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: SensorHistoryChartCard(siloId: 'silo-test'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hari 1–7'), findsOneWidget);
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();

    expect(find.text('Pembacaan Hari ke-3'), findsOneWidget);
    expect(find.text('Belum ada pembacaan pada hari ini.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('rentang terakhir grafik tetap menampilkan tujuh hari', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sensorChartProvider.overrideWith((ref, query) async {
            return _fixture(
              selectedDay: query.selectedDay,
              dayFrom: query.dayFrom,
              dayTo: query.dayTo,
            );
          }),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: SensorHistoryChartCard(siloId: 'silo-test'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.chevron_right_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.chevron_right_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Hari 15–21'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

SensorChartEntity _fixture({int? selectedDay, int dayFrom = 1, int dayTo = 7}) {
  final start = DateTime(2026, 6, 22);
  return SensorChartEntity(
    siloId: 'silo-test',
    fermentationCycleId: 'cycle-test',
    startDate: start,
    endDate: DateTime(2026, 7, 12),
    currentDay: 5,
    dayFrom: dayFrom,
    dayTo: dayTo,
    selectedDay: selectedDay,
    timeline: List.generate(21, (index) {
      final day = index + 1;
      return SensorChartTimelineEntity(
        day: day,
        date: start.add(Duration(days: index)),
        hasData: day <= 5,
        readingCount: day <= 5 ? 1 : 0,
        selected: day == selectedDay,
      );
    }),
    points: const [],
    selectedDayReadings: const [],
    analysis: const SensorChartAnalysisEntity(
      status: 'belum_ada_data',
      summary: 'Belum ada pembacaan sensor pada rentang yang dipilih.',
      suggestions: ['Pastikan sensor aktif.'],
      temperatureTrend: 'belum_cukup_data',
      waterContentTrend: 'belum_cukup_data',
      phTrend: 'belum_cukup_data',
      deltaGasTrend: 'belum_cukup_data',
    ),
  );
}
