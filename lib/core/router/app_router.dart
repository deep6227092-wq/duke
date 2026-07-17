/// GoRouter configuration for the application.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:ai_face_attendance/features/onboarding/presentation/onboarding_screen.dart';
import 'package:ai_face_attendance/features/dashboard/presentation/dashboard_screen.dart';
import 'package:ai_face_attendance/features/workers/presentation/worker_list_screen.dart';
import 'package:ai_face_attendance/features/workers/presentation/worker_form_screen.dart';
import 'package:ai_face_attendance/features/workers/presentation/worker_profile_screen.dart';
import 'package:ai_face_attendance/features/face_recognition/presentation/face_registration_screen.dart';
import 'package:ai_face_attendance/features/attendance/presentation/face_attendance_screen.dart';
import 'package:ai_face_attendance/features/attendance/presentation/face_leave_screen.dart';
import 'package:ai_face_attendance/features/attendance/presentation/attendance_history_screen.dart';
import 'package:ai_face_attendance/features/reports/presentation/reports_screen.dart';
import 'package:ai_face_attendance/features/analytics/presentation/analytics_screen.dart';
import 'package:ai_face_attendance/features/settings/presentation/settings_screen.dart';
import 'package:ai_face_attendance/features/backup/presentation/backup_screen.dart';
import 'package:ai_face_attendance/features/deleted_items/presentation/deleted_items_screen.dart';
import 'package:ai_face_attendance/features/onboarding/presentation/splash_screen.dart';
import 'package:ai_face_attendance/features/ai_chat/presentation/ai_chat_screen.dart';
import 'package:ai_face_attendance/shared/widgets/main_navigation_shell.dart';

/// Route names for type-safe navigation.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String dashboard = '/dashboard';
  static const String workers = '/workers';
  static const String workerForm = '/workers/form';
  static const String workerProfile = '/workers/profile/:id';
  static const String faceRegistration = '/face-registration/:workerId';
  static const String faceAttendance = '/face-attendance';
  static const String faceLeave = '/face-leave';
  static const String attendanceHistory = '/attendance-history';
  static const String reports = '/reports';
  static const String analytics = '/analytics';
  static const String settings = '/settings';
  static const String backup = '/backup';
  static const String deletedItems = '/deleted-items';
  static const String aiChat = '/ai-chat';
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return MainNavigationShell(child: child);
        },
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: AppRoutes.workers,
            builder: (context, state) => const WorkerListScreen(),
          ),
          GoRoute(
            path: AppRoutes.attendanceHistory,
            builder: (context, state) => const AttendanceHistoryScreen(),
          ),
          GoRoute(
            path: AppRoutes.aiChat,
            builder: (context, state) => const AiChatScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.workerForm,
        builder: (context, state) {
          final workerId = state.extra as int?;
          return WorkerFormScreen(workerId: workerId);
        },
      ),
      GoRoute(
        path: AppRoutes.workerProfile,
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return WorkerProfileScreen(workerId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.faceRegistration,
        builder: (context, state) {
          final workerId = int.parse(state.pathParameters['workerId']!);
          return FaceRegistrationScreen(workerId: workerId);
        },
      ),
      GoRoute(
        path: AppRoutes.faceAttendance,
        builder: (context, state) => const FaceAttendanceScreen(),
      ),
      GoRoute(
        path: AppRoutes.faceLeave,
        builder: (context, state) => const FaceLeaveScreen(),
      ),
      GoRoute(
        path: AppRoutes.reports,
        builder: (context, state) => const ReportsScreen(),
      ),
      GoRoute(
        path: AppRoutes.analytics,
        builder: (context, state) => const AnalyticsScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.backup,
        builder: (context, state) => const BackupScreen(),
      ),
      GoRoute(
        path: AppRoutes.deletedItems,
        builder: (context, state) => const DeletedItemsScreen(),
      ),
    ],
  );
});