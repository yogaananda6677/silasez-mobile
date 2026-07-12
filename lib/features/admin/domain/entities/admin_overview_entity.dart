class AdminSiloEntity {
  final String id;
  final String name;
  final int capacity;
  final String status;
  final int sensorCount;
  final int activeCycleCount;

  const AdminSiloEntity({
    required this.id,
    required this.name,
    required this.capacity,
    required this.status,
    required this.sensorCount,
    required this.activeCycleCount,
  });
}

class AdminFarmEntity {
  final String id;
  final String name;
  final String? address;
  final String livestockType;
  final int livestockCount;
  final String feedType;
  final String ownerName;
  final String ownerEmail;
  final List<AdminSiloEntity> silos;

  const AdminFarmEntity({
    required this.id,
    required this.name,
    required this.address,
    required this.livestockType,
    required this.livestockCount,
    required this.feedType,
    required this.ownerName,
    required this.ownerEmail,
    required this.silos,
  });
}

class PendingDeviceEntity {
  final String id;
  final String deviceId;
  final String name;
  final String type;
  final DateTime createdAt;

  const PendingDeviceEntity({
    required this.id,
    required this.deviceId,
    required this.name,
    required this.type,
    required this.createdAt,
  });
}

class AdminOverviewEntity {
  final int totalUsers;
  final int totalFarms;
  final int totalSilos;
  final int activeCycles;
  final int pendingDevices;
  final List<AdminFarmEntity> farms;

  const AdminOverviewEntity({
    required this.totalUsers,
    required this.totalFarms,
    required this.totalSilos,
    required this.activeCycles,
    required this.pendingDevices,
    required this.farms,
  });
}

class AdminDashboardData {
  final AdminOverviewEntity overview;
  final List<PendingDeviceEntity> pendingDevices;

  const AdminDashboardData({
    required this.overview,
    required this.pendingDevices,
  });
}
