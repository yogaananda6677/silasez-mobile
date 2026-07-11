/// Representasi satu kartu sensor di "Kondisi Real-time" (Suhu, Kadar Air,
/// Tingkat pH, Tekanan Gas).
///
class SensorReadingEntity {
  final String label;
  final String value;
  final String unit;
  final String status;
  final SensorType type;

  const SensorReadingEntity({
    required this.label,
    required this.value,
    required this.unit,
    required this.status,
    required this.type,
  });
}

enum SensorType { suhu, kadarAir, ph, methane, ammonia, co2 }
