import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/state/request_state.dart';
import '../../domain/entities/user_entity.dart';
import '../providers/session_notifier.dart';

/// Halaman pembuka yang mengecek apakah ada sesi login tersimpan
/// (auto-login) sebelum mengarahkan user ke Home atau Login.
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkSession());
  }

  Future<void> _checkSession() async {
    await ref.read(sessionNotifierProvider.notifier).checkSession();
    if (!mounted) return;

    final state = ref.read(sessionNotifierProvider);

    if (state is RequestSuccess<UserEntity?>) {
      final user = state.data;

      if (user != null) {
        // Bukan langsung ke Dashboard: harus lewat gate dulu untuk cek
        // apakah user sudah punya data Peternakan (Phase 4).
        context.go(AppRouter.peternakanGate);
      } else {
        context.go(AppRouter.login);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _SplashLogo(),
            SizedBox(height: 20),
            Text(
              'Menghubungkan ke server...',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
            SizedBox(height: 24),
            SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
          ],
        ),
      ),
    );
  }
}

/// Logo dengan fallback FlutterLogo jika asset belum tersedia di
/// assets/images/logo.png, supaya splash tidak menampilkan broken image.
class _SplashLogo extends StatelessWidget {
  const _SplashLogo();

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.png',
      width: 96,
      height: 96,
      errorBuilder: (context, error, stackTrace) {
        return const FlutterLogo(size: 96);
      },
    );
  }
}
