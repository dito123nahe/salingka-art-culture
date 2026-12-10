import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_theme.dart';
import 'booking_list_screen.dart';
import 'calendar_screen.dart';
import 'home_screen.dart';
import 'member_list_screen.dart';
import 'more_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        onLihatSemua: () => setState(() => _i = 2),
        onNavigateTab: (index) => setState(() => _i = index),
      ),
      const CalendarScreen(),
      const BookingListScreen(),
      const MemberListScreen(),
      const MoreScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: _i, children: pages),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: AppTheme.cardBorder(context), width: 1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: AppTheme.isDark(context) ? 0.25 : 0.05),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _i,
          height: 68,
          elevation: 0,
          onDestinationSelected: (v) => setState(() => _i = v),
          destinations: const [
            NavigationDestination(
              icon: Icon(LucideIcons.house),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(LucideIcons.calendar),
              label: 'Kalender',
            ),
            NavigationDestination(
              icon: Icon(LucideIcons.ticket),
              label: 'Booking',
            ),
            NavigationDestination(
              icon: Icon(LucideIcons.users),
              label: 'Anggota',
            ),
            NavigationDestination(
              icon: Icon(LucideIcons.layoutGrid),
              label: 'Lainnya',
            ),
          ],
        ),
      ),
    );
  }
}
