import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/app_store.dart';
import '../theme/app_theme.dart';
import 'admin_dashboard_screen.dart';
import 'dashboard_screen.dart';
import 'history_recap_screen.dart';
import 'notification_screen.dart';
import 'profile_screen.dart';
import 'replacement_search_screen.dart';
import 'schedule_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  void _openTab(int index) {
    setState(() => _currentIndex = index);
  }

  Widget _notifIcon(IconData icon, int unread) {
    if (unread <= 0) return Icon(icon);
    return Badge.count(count: unread, child: Icon(icon));
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final user = store.currentUser;
    final isAdmin = (user?.role ?? '').trim().toLowerCase() == 'admin';
    final unread = store.unreadNotificationCount;

    final List<Widget> screens = isAdmin
        ? [
            AdminDashboardScreen(
              onOpenNotifications: () => _openTab(3),
              onOpenProfile: () => _openTab(4),
            ),
            const ScheduleScreen(),
            const HistoryRecapScreen(),
            const NotificationScreen(),
            const ProfileScreen(),
          ]
        : [
            DashboardScreen(
              onOpenSchedule: () => _openTab(1),
              onOpenAssignments: () => _openTab(2),
              onOpenNotifications: () => _openTab(3),
              onOpenProfile: () => _openTab(4),
            ),
            const ScheduleScreen(),
            const ReplacementSearchScreen(),
            const NotificationScreen(),
            const ProfileScreen(),
          ];

    final destinations = isAdmin
        ? [
            const NavigationDestination(
              icon: Icon(Icons.space_dashboard_outlined),
              selectedIcon: Icon(Icons.space_dashboard_rounded),
              label: 'Beranda',
            ),
            const NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month_rounded),
              label: 'Jadwal',
            ),
            const NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart_rounded),
              label: 'Rekap',
            ),
            NavigationDestination(
              icon: _notifIcon(Icons.notifications_none_rounded, unread),
              selectedIcon:
                  _notifIcon(Icons.notifications_active_rounded, unread),
              label: 'Notifikasi',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Akun',
            ),
          ]
        : [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Beranda',
            ),
            const NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month_rounded),
              label: 'Jadwal',
            ),
            const NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              selectedIcon: Icon(Icons.assignment_rounded),
              label: 'Penugasan',
            ),
            NavigationDestination(
              icon: _notifIcon(Icons.notifications_none_rounded, unread),
              selectedIcon:
                  _notifIcon(Icons.notifications_active_rounded, unread),
              label: 'Notifikasi',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Akun',
            ),
          ];

    final safeIndex = _currentIndex.clamp(0, screens.length - 1).toInt();

    return Scaffold(
      body: IndexedStack(
        index: safeIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: safeIndex,
        onDestinationSelected: _openTab,
        backgroundColor: AppTheme.surface,
        indicatorColor: AppTheme.softBlue,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: destinations,
        height: 72,
        animationDuration: const Duration(milliseconds: 250),
      ),
    );
  }
}
