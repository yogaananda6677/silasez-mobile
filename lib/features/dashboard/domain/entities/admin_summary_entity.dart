import 'activity_entity.dart';

/// Ringkasan Dashboard untuk role Admin/Owner.
/// Seluruh isinya masih DUMMY (lihat DashboardDummyDataSource) karena
/// belum ada endpoint statistik lintas pengguna di backend.
class AdminSummaryEntity {
  final int totalUsers;
  final int activeSessions;
  final int needsAttentionCount;
  final List<UserStatusEntity> userStatuses;
  final List<ActivityEntity> recentActivities;

  const AdminSummaryEntity({
    required this.totalUsers,
    required this.activeSessions,
    required this.needsAttentionCount,
    required this.userStatuses,
    required this.recentActivities,
  });
}
