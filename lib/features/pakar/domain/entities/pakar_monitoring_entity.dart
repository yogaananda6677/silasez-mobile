class PakarReadingEntity {
  final double temperature;
  final double waterContent;
  final double ph;
  final double deltaGas;
  final DateTime recordedAt;

  const PakarReadingEntity({
    required this.temperature,
    required this.waterContent,
    required this.ph,
    required this.deltaGas,
    required this.recordedAt,
  });
}

class PakarFarmSummaryEntity {
  final String id;
  final String name;
  final String? address;
  final String ownerId;
  final String ownerName;
  final String livestockType;
  final int livestockCount;
  final int siloCount;
  final String condition;
  final String chatRoomId;
  final PakarReadingEntity? latestReading;

  const PakarFarmSummaryEntity({
    required this.id,
    required this.name,
    required this.address,
    required this.ownerId,
    required this.ownerName,
    required this.livestockType,
    required this.livestockCount,
    required this.siloCount,
    required this.condition,
    required this.chatRoomId,
    required this.latestReading,
  });
}

class PakarSiloEntity {
  final String id;
  final String name;
  final int capacity;
  final String status;
  final String condition;
  final PakarReadingEntity? latestReading;

  const PakarSiloEntity({
    required this.id,
    required this.name,
    required this.capacity,
    required this.status,
    required this.condition,
    required this.latestReading,
  });
}

class PakarFarmDetailEntity {
  final PakarFarmSummaryEntity farm;
  final List<PakarSiloEntity> silos;

  const PakarFarmDetailEntity({required this.farm, required this.silos});
}
