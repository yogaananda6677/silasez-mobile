import 'package:go_router/go_router.dart';

import '../../features/auth/domain/entities/user_entity.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/home/presentation/pages/main_shell_page.dart';
import '../../features/peternakan/domain/entities/peternakan_entity.dart';
import '../../features/peternakan/presentation/pages/peternakan_form_page.dart';
import '../../features/peternakan/presentation/pages/peternakan_gate_page.dart';
import '../../features/peternakan/presentation/pages/peternakan_list_page.dart';
import '../../features/profile/presentation/pages/change_password_page.dart';
import '../../features/profile/presentation/pages/edit_profile_page.dart';
import '../../features/chat/domain/entities/chat_room_entity.dart';
import '../../features/chat/presentation/pages/chat_conversation_page.dart';
import '../../features/silo/domain/entities/silo_entity.dart';
import '../../features/silo/presentation/pages/silo_form_page.dart';
import '../../features/silo/presentation/pages/silo_list_page.dart';
import '../../features/pakar/domain/entities/pakar_monitoring_entity.dart';
import '../../features/pakar/presentation/pages/pakar_farm_page.dart';
import '../../features/pakar/presentation/pages/pakar_silo_history_page.dart';

/// Konfigurasi routing terpusat aplikasi.
///
/// Semua navigasi antar halaman HARUS lewat named path di sini
/// (context.go / context.push), bukan Navigator.push manual, supaya
/// deep-link dan alur navigasi tetap konsisten & mudah dilacak.
class AppRouter {
  AppRouter._();

  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String editProfile = '/profile/edit';
  static const String changePassword = '/profile/change-password';
  static const String chatConversation = '/chat/room';
  static const String pakarFarm = '/pakar/farm';
  static const String pakarSiloHistory = '/pakar/silo/history';

  /// Gerbang wajib setelah login/auto-login, sebelum Dashboard. Lihat
  /// [PeternakanGatePage] untuk detail logic penguncian Dashboard.
  static const String peternakanGate = '/peternakan/gate';
  static const String peternakanList = '/peternakan';
  static const String peternakanForm = '/peternakan/form';

  static const String siloList = '/silo';
  static const String siloForm = '/silo/form';

  static final GoRouter router = GoRouter(
    initialLocation: splash,
    routes: [
      GoRoute(path: splash, builder: (context, state) => const SplashPage()),
      GoRoute(path: login, builder: (context, state) => const LoginPage()),
      GoRoute(
        path: register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(path: home, builder: (context, state) => const MainShellPage()),
      GoRoute(
        path: editProfile,
        builder: (context, state) =>
            EditProfilePage(initialUser: state.extra as UserEntity),
      ),
      GoRoute(
        path: changePassword,
        builder: (context, state) => const ChangePasswordPage(),
      ),
      GoRoute(
        path: peternakanGate,
        builder: (context, state) => const PeternakanGatePage(),
      ),
      GoRoute(
        path: peternakanList,
        builder: (context, state) => const PeternakanListPage(),
      ),
      GoRoute(
        path: peternakanForm,
        builder: (context, state) =>
            PeternakanFormPage(initialData: state.extra as PeternakanEntity?),
      ),
      GoRoute(
        path: chatConversation,
        builder: (context, state) =>
            ChatConversationPage(room: state.extra as ChatRoomEntity),
      ),
      GoRoute(
        path: pakarFarm,
        builder: (context, state) =>
            PakarFarmPage(farm: state.extra as PakarFarmSummaryEntity),
      ),
      GoRoute(
        path: pakarSiloHistory,
        builder: (context, state) {
          final args =
              state.extra
                  as ({String farmId, String farmName, PakarSiloEntity silo});
          return PakarSiloHistoryPage(
            farmId: args.farmId,
            farmName: args.farmName,
            silo: args.silo,
          );
        },
      ),
      GoRoute(
        path: siloList,
        builder: (context, state) => const SiloListPage(),
      ),
      GoRoute(
        path: siloForm,
        builder: (context, state) {
          // extra berupa record `(peternakanId: String, silo: SiloEntity?)`
          // — lihat pemanggilannya di `SiloListPage._openForm` &
          // `StartFermentationSheet` (via `silo_switcher_sheet.dart`).
          final args = state.extra as ({String peternakanId, SiloEntity? silo});
          return SiloFormPage(
            peternakanId: args.peternakanId,
            initialData: args.silo,
          );
        },
      ),
    ],
  );
}
