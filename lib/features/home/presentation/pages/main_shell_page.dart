import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/state/request_state.dart';
import '../../../auth/presentation/providers/session_notifier.dart';
import '../../../dashboard/presentation/pages/admin_dashboard_page.dart';
import '../../../dashboard/presentation/pages/peternak_dashboard_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../chat/presentation/pages/chat_room_list_page.dart';
import '../../../history/presentation/pages/history_page.dart';

/// Role backend: admin, peternak, pakar (lihat `app/core/enums.py`).
const String _roleAdmin = 'admin';

/// Shell utama aplikasi berisi bottom navigation (Dashboard, History,
/// Chat, Profile) sesuai desain referensi.
///
/// Tab Dashboard menampilkan halaman berbeda tergantung role user:
/// - `admin`             -> [AdminDashboardPage]
/// - `peternak` / `pakar` -> [PeternakDashboardPage]
///
/// Tab History & Chat masih placeholder karena belum waktunya di roadmap
/// (Phase 6 & belum terjadwal). Tab Profile sudah aktif penuh (Phase 3).
class MainShellPage extends ConsumerStatefulWidget {
  const MainShellPage({super.key});

  @override
  ConsumerState<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends ConsumerState<MainShellPage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final sessionState = ref.watch(sessionNotifierProvider);
    final role = switch (sessionState) {
      RequestSuccess(:final data) => data?.role,
      _ => null,
    };

    final dashboardTab = role == _roleAdmin
        ? const AdminDashboardPage()
        : const PeternakDashboardPage();

    final tabs = [
      dashboardTab,
      const HistoryPage(),
      const ChatRoomListPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            selectedIcon: Icon(Icons.chat_bubble_rounded),
            label: 'Chat',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
