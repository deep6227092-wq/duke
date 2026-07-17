/// Dashboard screen — the main hub with live stats, quick actions, and bottom actions.
library;

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:ai_face_attendance/core/constants/app_colors.dart';
import 'package:ai_face_attendance/core/constants/app_constants.dart';
import 'package:ai_face_attendance/core/router/app_router.dart';
import 'package:ai_face_attendance/core/utils/extensions.dart';
import 'package:ai_face_attendance/shared/widgets/common_widgets.dart';
import 'package:ai_face_attendance/features/dashboard/presentation/dashboard_providers.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  late Timer _clockTimer;
  String _currentTime = '';
  String _currentDate = '';

  @override
  void initState() {
    super.initState();
    _updateClock();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) => _updateClock());
  }

  void _updateClock() {
    final now = DateTime.now();
    setState(() {
      _currentTime = DateFormat('hh:mm:ss a').format(now);
      _currentDate = DateFormat('EEEE, MMMM dd, yyyy').format(now);
    });
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(dashboardStatsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: statsAsync.when(
          loading: () => const LoadingWidget(message: 'Loading dashboard...'),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (stats) => CustomScrollView(
            slivers: [
              // ─── Header ────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top row: Business name + Settings
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  stats.businessName,
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                ).animate().fadeIn(duration: 300.ms),
                                const SizedBox(height: 2),
                                Text(
                                  'Welcome, ${stats.adminName}',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: AppColors.neutral500,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => context.push(AppRoutes.settings),
                            icon: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.darkCard
                                    : AppColors.neutral100,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.settings_rounded, size: 22),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Date & Time Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [AppColors.primary, AppColors.primaryDark],
                          ),
                          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _currentDate,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _currentTime,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 28,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    '${stats.attendancePercentage.toStringAsFixed(0)}%',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const Text(
                                    'Attendance',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
                    ],
                  ),
                ),
              ),

              // ─── Stats Grid ────────────────────────────────────────
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: const SectionHeader(title: 'Today\'s Overview'),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverGrid(
                  delegate: SliverChildListDelegate([
                    StatCard(
                      title: 'Total Workers',
                      value: '${stats.totalWorkers}',
                      icon: Icons.groups_rounded,
                      color: AppColors.info,
                      onTap: () => context.push(AppRoutes.workers),
                    ),
                    StatCard(
                      title: 'Present',
                      value: '${stats.presentToday}',
                      icon: Icons.check_circle_rounded,
                      color: AppColors.present,
                    ),
                    StatCard(
                      title: 'Absent',
                      value: '${stats.absentToday}',
                      icon: Icons.cancel_rounded,
                      color: AppColors.absent,
                    ),
                    StatCard(
                      title: 'Late',
                      value: '${stats.lateToday}',
                      icon: Icons.schedule_rounded,
                      color: AppColors.late,
                    ),
                    StatCard(
                      title: 'Half Day',
                      value: '${stats.halfDayToday}',
                      icon: Icons.timelapse_rounded,
                      color: AppColors.halfDay,
                    ),
                    StatCard(
                      title: 'On Leave',
                      value: '${stats.onLeaveToday}',
                      icon: Icons.coffee_rounded,
                      color: AppColors.leave,
                    ),
                  ]),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.85,
                  ),
                ),
              ),

              // ─── Time Summary Cards ────────────────────────────────
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkCard : Colors.white,
                            borderRadius: BorderRadius.circular(AppConstants.cardRadius),
                            border: Border.all(
                              color: isDark ? AppColors.neutral700.withValues(alpha: 0.3) : AppColors.neutral200,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.timer_rounded, color: AppColors.secondary, size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Working Hours',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                stats.totalWorkingMinutes.minutesToHoursMinutes,
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.secondary,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkCard : Colors.white,
                            borderRadius: BorderRadius.circular(AppConstants.cardRadius),
                            border: Border.all(
                              color: isDark ? AppColors.neutral700.withValues(alpha: 0.3) : AppColors.neutral200,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.coffee_rounded, color: AppColors.leave, size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Leave Time',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                stats.totalLeaveMinutesToday.minutesToHoursMinutes,
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.leave,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.05, end: 0),
                ),
              ),

              // ─── Quick Actions ─────────────────────────────────────
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: const SectionHeader(title: 'Quick Actions'),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      QuickActionButton(
                        label: 'Face\nAttendance',
                        icon: Icons.face_retouching_natural,
                        color: AppColors.primary,
                        onTap: () => context.push(AppRoutes.faceAttendance),
                      ),
                      QuickActionButton(
                        label: 'Temp\nLeave',
                        icon: Icons.coffee_rounded,
                        color: AppColors.leave,
                        onTap: () => context.push(AppRoutes.faceLeave),
                      ),
                      QuickActionButton(
                        label: 'Add\nWorker',
                        icon: Icons.person_add_rounded,
                        color: AppColors.secondary,
                        onTap: () => context.push(AppRoutes.workerForm),
                      ),
                      QuickActionButton(
                        label: 'Worker\nList',
                        icon: Icons.groups_rounded,
                        color: AppColors.info,
                        onTap: () => context.push(AppRoutes.workers),
                      ),
                      QuickActionButton(
                        label: 'Reports',
                        icon: Icons.assessment_rounded,
                        color: AppColors.warning,
                        onTap: () => context.push(AppRoutes.reports),
                      ),
                    ],
                  ),
                ),
              ),

              // ─── Bottom Actions ────────────────────────────────────
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: const SectionHeader(title: 'Tools'),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      _buildToolButton(
                        context,
                        icon: Icons.analytics_rounded,
                        label: 'Analytics',
                        color: AppColors.info,
                        onTap: () => context.push(AppRoutes.analytics),
                      ),
                      const SizedBox(width: 12),
                      _buildToolButton(
                        context,
                        icon: Icons.history_rounded,
                        label: 'History',
                        color: AppColors.secondary,
                        onTap: () => context.push(AppRoutes.attendanceHistory),
                      ),
                      const SizedBox(width: 12),
                      _buildToolButton(
                        context,
                        icon: Icons.backup_rounded,
                        label: 'Backup',
                        color: AppColors.success,
                        onTap: () => context.push(AppRoutes.backup),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      _buildToolButton(
                        context,
                        icon: Icons.delete_outline_rounded,
                        label: 'Deleted',
                        color: AppColors.error,
                        onTap: () => context.push(AppRoutes.deletedItems),
                      ),
                      const SizedBox(width: 12),
                      _buildToolButton(
                        context,
                        icon: Icons.share_rounded,
                        label: 'Share Report',
                        color: AppColors.warning,
                        onTap: () => context.push(AppRoutes.reports),
                      ),
                      const SizedBox(width: 12),
                      _buildToolButton(
                        context,
                        icon: Icons.settings_rounded,
                        label: 'Settings',
                        color: AppColors.neutral500,
                        onTap: () => context.push(AppRoutes.settings),
                      ),
                    ],
                  ),
                ),
              ),

              const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.aiChat),
        backgroundColor: Colors.transparent,
        elevation: 0,
        highlightElevation: 0,
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.primaryDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.4),
                blurRadius: 12,
                spreadRadius: 2,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.assistant_rounded,
            color: Colors.white,
            size: 28,
          ),
        ),
      ).animate(
        onPlay: (controller) => controller.repeat(reverse: true),
      ).scaleXY(
        begin: 0.95,
        end: 1.05,
        duration: 1500.ms,
        curve: Curves.easeInOut,
      ),
    );
  }

  Widget _buildToolButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isDark
                  ? AppColors.neutral700.withValues(alpha: 0.3)
                  : AppColors.neutral200,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.neutral300 : AppColors.neutral600,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}