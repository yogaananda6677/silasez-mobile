import 'package:flutter/material.dart';

/// Tombol utama reusable yang otomatis menampilkan loading indicator
/// dan men-disable dirinya sendiri saat [isLoading] true.
///
/// Dipakai di semua form submit (login, register, dll) supaya state
/// Loading tidak perlu diulang-ulang manual di tiap halaman.
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: Colors.white,
              ),
            )
          : Text(label),
    );
  }
}
