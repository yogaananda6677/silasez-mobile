import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:silasez_mobile/features/dashboard/domain/entities/sensor_chart_entity.dart';
import 'package:silasez_mobile/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:silasez_mobile/features/dashboard/presentation/widgets/sensor_history_chart_card.dart';

void main() {
  testWidgets('timeline grafik dapat memilih hari ke-3', (tester) async {
    final queries = <SensorChartQuery>[];
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sensorChartProvider.overrideWith((ref, query) async {
            queries.add(query);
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

    expect(find.text('Semua Hari • 1–21'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('combined-metrics-chart')),
      findsOneWidget,
    );
    expect(queries.last.dayFrom, 1);
    expect(queries.last.dayTo, 21);
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Semua'))
          .selected,
      isTrue,
    );
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();

    expect(find.text('Hari 1–7 • Hari 3 dipilih'), findsOneWidget);
    expect(queries.last.dayFrom, 1);
    expect(queries.last.dayTo, 7);
    expect(queries.last.selectedDay, 3);
    expect(
      find.byKey(const ValueKey('combined-metrics-chart')),
      findsOneWidget,
    );
    expect(find.text('Pembacaan Hari ke-3'), findsOneWidget);
    expect(find.text('Belum ada pembacaan pada hari ini.'), findsOneWidget);

    await tester.tap(find.text('Lihat 1–21'));
    await tester.pumpAndSettle();
    expect(find.text('Semua Hari • 1–21'), findsOneWidget);
    expect(queries.last.dayFrom, 1);
    expect(queries.last.dayTo, 21);
    expect(queries.last.selectedDay, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('filter parameter tetap tersedia dari tampilan semua', (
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

    await tester.tap(find.widgetWithText(ChoiceChip, 'Suhu'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('combined-metrics-chart')), findsNothing);
    expect(find.text('Semua Hari • 1–21'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('memilih hari mempertahankan grafik dan posisi scroll', (
    tester,
  ) async {
    final selectionResponse = Completer<void>();
    final scrollController = ScrollController();
    addTearDown(scrollController.dispose);
    await tester.binding.setSurfaceSize(const Size(390, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sensorChartProvider.overrideWith((ref, query) async {
            if (query.selectedDay != null) await selectionResponse.future;
            return _fixture(
              selectedDay: query.selectedDay,
              dayFrom: query.dayFrom,
              dayTo: query.dayTo,
            );
          }),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(16),
              child: const SensorHistoryChartCard(siloId: 'silo-test'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('3'), 120);
    final offsetBeforeSelection = scrollController.offset;

    await tester.tap(find.text('3'));
    await tester.pump();

    expect(
      find.byKey(const ValueKey('combined-metrics-chart')),
      findsOneWidget,
    );
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(scrollController.offset, closeTo(offsetBeforeSelection, .1));

    selectionResponse.complete();
    await tester.pumpAndSettle();
    expect(find.text('Pembacaan Hari ke-3'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

SensorChartEntity _fixture({
  int? selectedDay,
  int dayFrom = 1,
  int dayTo = 21,
}) {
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
    points: List.generate(dayTo - dayFrom + 1, (index) {
      final day = dayFrom + index;
      return SensorChartPointEntity(
        day: day,
        date: start.add(Duration(days: index)),
        readingCount: 2,
        temperatureAvg: 30 - day * .15,
        temperatureMin: 29 - day * .15,
        temperatureMax: 31 - day * .15,
        waterContentAvg: 92 - day * .35,
        waterContentMin: 91 - day * .35,
        waterContentMax: 93 - day * .35,
        phAvg: 7.8 - day * .18,
        phMin: 7.7 - day * .18,
        phMax: 7.9 - day * .18,
        deltaGasAvg: 140 + day * 10,
        deltaGasMin: 135 + day * 10,
        deltaGasMax: 145 + day * 10,
        classification: 'Berlangsung',
      );
    }),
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
