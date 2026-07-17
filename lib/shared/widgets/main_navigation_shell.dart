import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ai_face_attendance/core/constants/app_colors.dart';
import 'package:ai_face_attendance/core/router/app_router.dart';

class MainNavigationShell extends StatelessWidget {
  final Widget child;

  const MainNavigationShell({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    int selectedIndex = 0;
    if (location.startsWith('/workers')) {
      selectedIndex = 1;
    } else if (location.startsWith('/attendance-history')) {
      selectedIndex = 2;
    } else if (location.startsWith('/ai-chat')) {
      selectedIndex = 3;
    }

    void onTap(int index) {
      if (index == selectedIndex) return;
      switch (index) {
        case 0:
          context.go(AppRoutes.dashboard);
          break;
        case 1:
          context.go(AppRoutes.workers);
          break;
        case 2:
          context.go(AppRoutes.attendanceHistory);
          break;
        case 3:
          context.go(AppRoutes.aiChat);
          break;
      }
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: onTap,
        backgroundColor: isDark ? AppColors.darkCard : Colors.white,
        indicatorColor: AppColors.primary.withValues(alpha: 0.15),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded, color: AppColors.primary),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups_rounded, color: AppColors.primary),
            label: 'Workers',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history_rounded, color: AppColors.primary),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.assistant_outlined),
            selectedIcon: Icon(Icons.assistant_rounded, color: AppColors.primary),
            label: 'AI Assistant',
          ),
        ],
      ),
    );
  }
}