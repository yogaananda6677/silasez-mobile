import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/state/request_state.dart';
import '../../../auth/presentation/providers/session_notifier.dart';
import '../providers/peternakan_list_notifier.dart';
import 'peternakan_form_page.dart';

/// Gerbang (gate) sebelum masuk Dashboard, dijalankan setiap kali user
/// baru login / auto-login lewat Splash (Phase 4).
///
/// Mengecek `GET /peternakan`:
/// - List kosong  -> Dashboard TERKUNCI, tampilkan langsung form
///   "Isi Data Peternakan" (mode onboarding, tidak bisa di-back).
/// - List terisi  -> lanjut ke Dashboard ([AppRouter.home]).
/// - Gagal memuat -> tampilkan error + tombol coba lagi (mis. tidak ada
///   koneksi internet saat splash).
class PeternakanGatePage extends ConsumerWidget {
  const PeternakanGatePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionNotifierProvider);
    final role = switch (session) {
      RequestSuccess(:final data) => data?.role,
      _ => null,
    };

    // Hanya peternak yang wajib mengisi data peternakan saat onboarding.
    // Admin dan pakar langsung masuk ke dashboard sesuai role masing-masing.
    if (role != null && role != 'peternak') {
      return const _GateHomeRedirect();
    }

    final state = ref.watch(peternakanListNotifierProvider);

    return switch (state) {
      RequestInitial() || RequestLoading() => const _GateLoading(),
      RequestFailure(:final message) => _GateError(
        message: message,
        onRetry: () => ref.read(peternakanListNotifierProvider.notifier).load(),
      ),
      RequestSuccess(:final data) => _GateResolved(
        hasPeternakan: data.isNotEmpty,
      ),
    };
  }
}

class _GateHomeRedirect extends StatefulWidget {
  const _GateHomeRedirect();

  @override
  State<_GateHomeRedirect> createState() => _GateHomeRedirectState();
}

class _GateHomeRedirectState extends State<_GateHomeRedirect> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go(AppRouter.home);
    });
  }

  @override
  Widget build(BuildContext context) => const _GateLoading();
}

class _GateResolved extends StatefulWidget {
  final bool hasPeternakan;

  const _GateResolved({required this.hasPeternakan});

  @override
  State<_GateResolved> createState() => _GateResolvedState();
}

class _GateResolvedState extends State<_GateResolved> {
  @override
  void initState() {
    super.initState();
    if (widget.hasPeternakan) {
      // Dijadwalkan setelah frame pertama supaya tidak navigasi di
      // tengah proses build.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go(AppRouter.home);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.hasPeternakan) {
      // Sambil menunggu callback navigasi di atas jalan.
      return const _GateLoading();
    }

    // Dashboard terkunci: langsung render form onboarding di route ini
    // (bukan push ke route baru) supaya tidak bisa di-back ke Dashboard.
    return const PeternakanFormPage(isOnboarding: true);
  }
}

class _GateLoading extends StatelessWidget {
  const _GateLoading();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.white,
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

class _GateError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _GateError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.wifi_off_rounded,
                color: AppColors.error,
                size: 40,
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: onRetry,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
