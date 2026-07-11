# SilaseZ Mobile

SilaseZ Mobile adalah aplikasi Flutter untuk memantau dan mengelola proses fermentasi silase berbasis IoT. Aplikasi mendukung alur kerja peternak, pakar, dan admin melalui REST API serta komunikasi konsultasi secara realtime.

## Fitur

- Autentikasi JWT, registrasi, auto-login, dan manajemen profil.
- Pengelolaan peternakan dan lokasi berbasis OpenStreetMap.
- Pengelolaan multi-silo dan siklus fermentasi.
- Dashboard pembacaan sensor aktual: suhu, kelembapan, pH, CH4, NH3, dan CO2.
- Riwayat sensor yang dikelompokkan berdasarkan sesi fermentasi.
- Konsultasi peternak dan pakar melalui chat WebSocket.
- Hak akses berbeda untuk peternak, pakar, dan admin.

## Teknologi

- Flutter dan Material 3
- Riverpod
- Dio
- GoRouter
- WebSocket
- Flutter Secure Storage
- flutter_map dan OpenStreetMap
- json_serializable

## Arsitektur

Project menggunakan feature-first architecture dengan pemisahan data, domain, dan presentation:

```text
lib/
├── core/
└── features/
    ├── auth/
    ├── chat/
    ├── dashboard/
    ├── history/
    ├── peternakan/
    ├── profile/
    └── silo/
```

Aliran data utama:

```text
UI -> Riverpod Notifier -> Repository -> Dio/WebSocket -> SilaseZ API
```

## Menjalankan Project

Pastikan Flutter SDK tersedia, kemudian jalankan:

```bash
flutter pub get
flutter run
```

Backend lokal secara default menggunakan port `8002`. Sesuaikan alamat API pada `lib/core/network/api_endpoints.dart` dengan emulator atau perangkat yang digunakan.

## Validasi

```bash
flutter analyze
flutter test
```

## Backend

REST API, PostgreSQL, MQTT, dan WebSocket tersedia pada repository `silasez-backend` di akun GitHub yang sama.

## Catatan

Project ini dikembangkan sebagai aplikasi portofolio sistem monitoring fermentasi silase. Kredensial, konfigurasi lokal, build output, dan data pengguna tidak disertakan dalam repository.
