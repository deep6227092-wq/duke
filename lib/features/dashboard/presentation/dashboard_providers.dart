import 'package:flutter_riverpod/flutter_riverpod.dart';

class DashboardStats {
  final String businessName = 'My Enterprise';
  final String adminName = 'Admin';
  final double attendancePercentage = 95.0;
  final int totalWorkers = 100;
  final int presentToday = 90;
  final int absentToday = 2;
  final int lateToday = 3;
  final int halfDayToday = 0;
  final int onLeaveToday = 5;
  final int totalWorkingMinutes = 480;
  final int totalLeaveMinutesToday = 60;
}

final dashboardStatsProvider = FutureProvider<DashboardStats>((ref) async {
  await Future.delayed(const Duration(milliseconds: 500));
  return DashboardStats();
});
