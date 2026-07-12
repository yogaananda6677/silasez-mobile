import 'package:flutter_test/flutter_test.dart';
import 'package:silasez_mobile/features/history/domain/entities/history_entity.dart';
import 'package:silasez_mobile/features/silo/domain/entities/fermentation_cycle_entity.dart';

void main() {
  test('readingsFor hanya mengambil log pada silo dan rentang sesi', () {
    final start = DateTime(2026, 7, 10);
    final cycle = FermentationCycleEntity(
      id: 'cycle-1',
      siloId: 'silo-1',
      siloNama: 'Silo 1',
      peternakanId: 'farm-1',
      startDate: start,
      endDate: DateTime(2026, 7, 20),
      actualEndDate: DateTime(2026, 7, 12),
      plannedDurationDays: 10,
      currentDay: 3,
      isOverdue: false,
      startDayName: 'Jumat',
      endDayName: 'Senin',
      status: 'completed',
      catatan: null,
      createdAt: start,
    );
    SensorHistoryEntity reading(String id, String siloId, DateTime date) {
      return SensorHistoryEntity(
        id: id,
        siloId: siloId,
        siloName: 'Silo',
        temperature: 30,
        waterContent: 60,
        ph: 4.5,
        deltaGas: 10,
        fermentationDay: 2,
        phase: 'fermentation',
        classification: 'Fermentasi Berlangsung',
        recordedAt: date,
      );
    }

    final history = FermentationHistoryEntity(
      peternakanId: 'farm-1',
      sensorLogs: [
        reading('valid', 'silo-1', DateTime(2026, 7, 11)),
        reading('wrong-silo', 'silo-2', DateTime(2026, 7, 11)),
        reading('outside', 'silo-1', DateTime(2026, 7, 13)),
      ],
      cycles: [cycle],
    );

    expect(history.readingsFor(cycle).map((item) => item.id), ['valid']);
  });
}
