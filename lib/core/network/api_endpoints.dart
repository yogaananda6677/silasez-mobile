import 'dart:io' show Platform;

/// Kumpulan konstanta endpoint & base URL API SilaseZ.
///
/// Backend FastAPI di-expose lewat docker-compose pada host port 8002
/// (container port 8000, lihat docker-compose.yml backend).
class ApiEndpoints {
  ApiEndpoints._();

  /// TODO: Sesuaikan dengan environment tempat backend berjalan.
  /// - Android Emulator  -> 10.0.2.2 (alias localhost host dari emulator)
  /// - iOS Simulator     -> 127.0.0.1
  /// - HP fisik / device -> IP LAN komputer yang menjalankan backend (mis. 192.168.1.10)
  static String get baseUrl {
    if (Platform.isAndroid) {
      return 'https://silasez.skilllens.my.id';
    }
    return 'http://127.0.0.1:8002';
  }

  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';

  // Users
  static const String profile = '/users/me';

  /// Multipart POST, field file bernama `file` (dikonfirmasi dari
  /// `app/api/users.py` & `app/services/user_service.py` backend).
  static const String profilePhoto = '/users/me/photo';

  /// Dikonfirmasi dari `app/api/users.py` backend.
  static const String changePassword = '/users/me/change-password';

  // Peternakan (CRUD lengkap - Phase 4). Dipakai juga oleh Dashboard
  // untuk menampilkan nama peternakan asli milik user.
  static const String peternakan = '/peternakan';

  /// `GET/PATCH/DELETE /peternakan/{id}`.
  static String peternakanDetail(String id) => '$peternakan/$id';

  /// Backend menyimpan `photo_url` sebagai path relatif (mis.
  /// `/static/photos/xxx.jpg`, lihat `user_service.py` -> `UPLOAD_DIR`
  /// yang di-mount ke `/static` di `main.py`), bukan URL penuh.
  /// Dipakai [ProfileAvatar] supaya foto profil bisa langsung ditampilkan
  /// lewat `NetworkImage` tanpa perlu prefix manual di tiap widget.
  static String resolveMediaUrl(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    return '$baseUrl$path';
  }

  // Chat
  static const String chatRooms = '/chat/rooms';
  static String chatMessages(String roomId) => '/chat/$roomId/messages';
  static String chatAttachments(String roomId) => '/chat/$roomId/attachments';
  static String chatRoomClose(String roomId) => '/chat/$roomId/close';

  /// Base URL untuk koneksi WebSocket, diturunkan dari [baseUrl] dengan
  /// mengganti skema http(s) -> ws(s). Backend mengekspos endpoint
  /// realtime chat di `app/websocket/routes.py` (`/ws/chat/{room_id}`).
  static String get wsBaseUrl {
    if (baseUrl.startsWith('https://')) {
      return baseUrl.replaceFirst('https://', 'wss://');
    }
    return baseUrl.replaceFirst('http://', 'ws://');
  }

  /// `WS /ws/chat/{room_id}`. Dipakai [ChatSocketService] supaya pesan
  /// baru (dari pakar/AI) langsung nongol tanpa perlu refresh manual.
  static String chatSocket(String roomId) => '$wsBaseUrl/ws/chat/$roomId';

  // Users - Pakar (untuk modal pilih pakar)
  static const String pakarList = '/users/pakar';

  // Admin
  static const String adminOverview = '/admin/overview';
  static const String adminPakar = '/admin/pakar';
  static const String adminPendingDevices = '/admin/devices/pending';
  static String adminApproveDevice(String sensorId) =>
      '/admin/devices/$sensorId/approve';

  // Notifications
  static const String notifications = '/notifications';
  static String notificationRead(String id) => '$notifications/$id/read';
  static const String notificationsReadAll = '$notifications/read-all';
  static const String notificationDevices = '$notifications/devices';

  // Monitoring peternakan untuk role pakar.
  static const String pakarPeternakan = '/pakar/peternakan';
  static String pakarPeternakanHistory(String peternakanId) =>
      '$pakarPeternakan/$peternakanId/riwayat';

  /// Bisa diakses pemilik peternakan atau pakar yang punya hubungan
  /// konsultasi dengan pemiliknya. Otorisasi tetap divalidasi backend.
  static String peternakanHistory(String peternakanId) =>
      '$peternakan/$peternakanId/riwayat';

  // Silo (multi-silo per peternakan)
  static String silosByPeternakan(String peternakanId) =>
      '$peternakan/$peternakanId/silo';
  static String siloDetail(String siloId) => '/silo/$siloId';
  static String latestSiloSensor(String siloId) =>
      '/silo/$siloId/sensor/terbaru';
  static String siloSensorChart(String siloId) => '/silo/$siloId/sensor/grafik';

  // Fermentasi (siklus fermentasi per silo)
  static String fermentasiMulai(String siloId) =>
      '/silo/$siloId/fermentasi/mulai';
  static String fermentasiAktif(String siloId) =>
      '/silo/$siloId/fermentasi/aktif';
  static String fermentasiHistory(String siloId) => '/silo/$siloId/fermentasi';
  static String fermentasiSelesai(String cycleId) =>
      '/fermentasi/$cycleId/selesai';
}
