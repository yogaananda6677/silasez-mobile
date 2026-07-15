import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:silasez_mobile/features/history/domain/entities/history_entity.dart';
import 'package:silasez_mobile/features/history/presentation/widgets/history_reading_card.dart';

void main() {
  testWidgets('kartu history menampilkan gas dan output klasifikasi lengkap', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final reading = SensorHistoryEntity(
      id: 'reading-1',
      siloId: 'silo-1',
      siloName: 'Silo Demo',
      temperature: 26.8,
      waterContent: 84.4,
      ph: 4.01,
      deltaGas: 148,
      fermentationDay: 21,
      phase: 'stabil',
      classification: 'F. Ideal',
      recordedAt: DateTime(2026, 7, 12, 16),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: HistoryReadingCard(reading: reading, isLatest: true),
          ),
        ),
      ),
    );

    expect(find.text('Δ Gas 148'), findsOneWidget);
    expect(find.text('Output: F. Ideal'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
