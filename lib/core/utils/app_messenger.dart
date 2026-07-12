import 'package:flutter/material.dart';

/// Key global untuk ScaffoldMessenger, supaya notifikasi (SnackBar) bisa
/// ditampilkan dari luar widget tree — misalnya dari [DioClient] saat
/// auto-logout terjadi karena sesi habis, di mana tidak ada BuildContext
/// yang valid untuk dipakai.
final GlobalKey<ScaffoldMessengerState> rootScaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

void showGlobalSnackBar(String message, {Color? backgroundColor}) {
  rootScaffoldMessengerKey.currentState?.showSnackBar(
    SnackBar(content: Text(message), backgroundColor: backgroundColor),
  );
}
