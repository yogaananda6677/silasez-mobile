/// Satu baris di kartu "Status Pengguna" pada Dashboard Admin/Owner.
/// DUMMY — belum ada endpoint agregasi status user per peternakan.
class UserStatusEntity {
  final String name;
  final String statusLabel;
  final UserStatusLevel level;

  const UserStatusEntity({
    required this.name,
    required this.statusLabel,
    required this.level,
  });
}

enum UserStatusLevel { normal, warning }

/// Satu baris di "Aktivitas Terbaru". DUMMY — belum ada endpoint activity
/// log lintas peternakan.
class ActivityEntity {
  final String actorName;
  final String description;
  final String timeAgo;
  final UserStatusLevel level;

  const ActivityEntity({
    required this.actorName,
    required this.description,
    required this.timeAgo,
    required this.level,
  });
}
