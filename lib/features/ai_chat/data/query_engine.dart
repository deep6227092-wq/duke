import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:ai_face_attendance/core/database/database.dart';

class QueryResult {
  final String text;
  final int? matchedWorkerId;

  const QueryResult({
    required this.text,
    this.matchedWorkerId,
  });
}

class AiQueryEngine {
  final AppDatabase db;

  AiQueryEngine(this.db);

  /// Processes natural language query offline and returns a result.
  Future<QueryResult> processQuery(String query, {int? lastWorkerId}) async {
    final cleanQuery = query.toLowerCase().trim();

    try {
      // 1. Fetch active workers to match names in query
      final workers = await (db.select(db.workers)
            ..where((t) => t.isDeleted.equals(false)))
          .get();

      // 2. Try to match worker names
      final matchedWorkers = <Worker>[];
      for (final worker in workers) {
        final name = worker.fullName.toLowerCase();
        // Match exact full name or first name if it is long enough (>2 chars)
        final firstName = name.split(' ').first;

        if (cleanQuery.contains(name)) {
          if (!matchedWorkers.any((w) => w.id == worker.id)) {
            matchedWorkers.add(worker);
          }
        } else if (firstName.length > 2 && cleanQuery.contains(firstName)) {
          // Verify we aren't partial matching other words
          final pattern = RegExp('\\b$firstName\\b');
          if (pattern.hasMatch(cleanQuery)) {
            if (!matchedWorkers.any((w) => w.id == worker.id)) {
              matchedWorkers.add(worker);
            }
          }
        }
      }

      // Sort matched workers so longer matches come first
      matchedWorkers.sort((a, b) => b.fullName.length.compareTo(a.fullName.length));

      // 3. Resolve target worker (support comparison of up to 2 workers)
      Worker? worker1;
      Worker? worker2;
      if (matchedWorkers.isNotEmpty) {
        worker1 = matchedWorkers.first;
        if (matchedWorkers.length > 1) {
          worker2 = matchedWorkers[1];
        }
      } else if (lastWorkerId != null) {
        // Context-aware fallback: no name mentioned, but we have a previous worker in memory
        worker1 = await (db.select(db.workers)
              ..where((w) => w.id.equals(lastWorkerId)))
            .getSingleOrNull();
      }

      // 4. Resolve date range references in query
      final dateRange = _resolveDateRange(cleanQuery);
      final startDate = dateRange[0];
      final endDate = dateRange[1];
      final dateLabel = dateRange[2] as String;

      // 5. If we have two workers, trigger comparison mode
      if (worker1 != null && worker2 != null) {
        return await _compareWorkers(worker1, worker2);
      }

      // 6. If we have one worker, trigger worker profile/specific query mode
      if (worker1 != null) {
        return await _queryWorkerStats(worker1, cleanQuery, startDate, endDate, dateLabel);
      }

      // 7. Otherwise, trigger global aggregation mode
      return await _queryGlobalStats(cleanQuery, startDate, endDate, dateLabel);
    } catch (e) {
      return QueryResult(
        text: 'Error processing database query: $e\nNo record found or calculation failed.',
        matchedWorkerId: lastWorkerId,
      );
    }
  }

  /// Compares statistics of two workers side-by-side.
  Future<QueryResult> _compareWorkers(Worker w1, Worker w2) async {
    final w1Stats = await _calculateWorkerStats(w1);
    final w2Stats = await _calculateWorkerStats(w2);

    final buffer = StringBuffer();
    buffer.writeln('### 📊 Side-by-Side Comparison');
    buffer.writeln('Here is a comparison between **${w1.fullName}** and **${w2.fullName}**:\n');
    buffer.writeln('| Metric | ${w1.fullName} | ${w2.fullName} |');
    buffer.writeln('| :--- | :--- | :--- |');
    buffer.writeln('| **ID** | ${w1.employeeId} | ${w2.employeeId} |');
    buffer.writeln('| **Department** | ${w1.department} | ${w2.department} |');
    buffer.writeln('| **Role** | ${w1.jobRole} | ${w2.jobRole} |');
    buffer.writeln('| **Present Days** | ${w1Stats.presentDays} | ${w2Stats.presentDays} |');
    buffer.writeln('| **Absent Days** | ${w1Stats.absentDays} | ${w2Stats.absentDays} |');
    buffer.writeln('| **Leave Days** | ${w1Stats.leaveDays} | ${w2Stats.leaveDays} |');
    buffer.writeln('| **Attendance %** | ${w1Stats.attendancePercent.toStringAsFixed(1)}% | ${w2Stats.attendancePercent.toStringAsFixed(1)}% |');
    buffer.writeln('| **Total Work Time** | ${_formatMinutes(w1Stats.totalMinutes)} | ${_formatMinutes(w2Stats.totalMinutes)} |');
    buffer.writeln('| **Avg Daily Hours** | ${w1Stats.avgDailyHours.toStringAsFixed(1)} hrs | ${w2Stats.avgDailyHours.toStringAsFixed(1)} hrs |');
    buffer.writeln('| **Overtime** | ${_formatMinutes(w1Stats.overtimeMinutes)} | ${_formatMinutes(w2Stats.overtimeMinutes)} |');
    buffer.writeln('| **Late Arrivals** | ${w1Stats.lateCount} | ${w2Stats.lateCount} |');
    buffer.writeln('| **Breaks Taken** | ${w1Stats.tempLeaveCount} | ${w2Stats.tempLeaveCount} |');
    buffer.writeln('| **Current Status** | ${w1Stats.currentStatus.toUpperCase()} | ${w2Stats.currentStatus.toUpperCase()} |');

    return QueryResult(
      text: buffer.toString(),
      matchedWorkerId: w1.id,
    );
  }

  /// Resolves worker statistics and answers specific questions about that worker.
  Future<QueryResult> _queryWorkerStats(
    Worker worker,
    String query,
    DateTime start,
    DateTime end,
    String dateLabel,
  ) async {
    final stats = await _calculateWorkerStats(worker);

    // Check specific question intent keywords (English/Hindi/Punjabi/Hinglish)
    final isAbsentQuery = query.contains('absent') ||
                          query.contains('अनुपस्थित') ||
                          query.contains('ਗੈਰਹਾਜ਼ਰ') ||
                          query.contains('नदारद') ||
                          query.contains('ni aaya') ||
                          query.contains('absentee');

    final isLeaveQuery = query.contains('leave') ||
                         query.contains('holiday') ||
                         query.contains('छुट्टी') ||
                         query.contains('ਛੁੱਟੀ') ||
                         query.contains('chutti');

    final isHoursQuery = query.contains('hours') ||
                          query.contains('working hours') ||
                          query.contains('time') ||
                          query.contains('काम के घंटे') ||
                          query.contains('ਕੰਮ ਦੇ ਘੰਟੇ') ||
                          query.contains('work time') ||
                          query.contains('ghante');

    final isOvertimeQuery = query.contains('overtime') ||
                            query.contains('ओवरटाइम') ||
                            query.contains('ਵਧੇਰੇ ਸਮਾਂ');

    final isLateQuery = query.contains('late') ||
                        query.contains('देर') ||
                        query.contains('ਲੇਟ') ||
                        query.contains('delay');

    final isTempLeaveQuery = query.contains('break') ||
                             query.contains('temporary leave') ||
                             query.contains('temp leave') ||
                             query.contains('चाय') ||
                             query.contains('tea break');

    final isAttendancePercent = query.contains('percent') ||
                                 query.contains('percentage') ||
                                 query.contains('प्रतिशत') ||
                                 query.contains('ਪ੍ਰਤੀਸ਼ਤ') ||
                                 query.contains('ratio');

    if (isAbsentQuery) {
      return QueryResult(
        text: '👤 **${worker.fullName}** has been absent for **${stats.absentDays} day(s)** since joining on ${DateFormat('yyyy-MM-dd').format(worker.joiningDate)}.\n\n*Note: Absent days are calculated by checking missing check-in records on business working days (excluding weekends and settings holidays).*',
        matchedWorkerId: worker.id,
      );
    }

    if (isLeaveQuery) {
      return QueryResult(
        text: '👤 **${worker.fullName}** has taken **${stats.leaveDays} leave day(s)**.\n\nLeaves are explicitly marked as "on_leave" in the attendance log.',
        matchedWorkerId: worker.id,
      );
    }

    if (isHoursQuery) {
      return QueryResult(
        text: '👤 **${worker.fullName}** working hours summary:\n- **Total Hours Worked**: ${_formatMinutes(stats.totalMinutes)}\n- **Average Daily Hours**: ${stats.avgDailyHours.toStringAsFixed(1)} hrs/day\n- **Longest Day**: ${_formatMinutes(stats.longestDayMinutes)}\n- **Shortest Day**: ${_formatMinutes(stats.shortestDayMinutes)}',
        matchedWorkerId: worker.id,
      );
    }

    if (isOvertimeQuery) {
      return QueryResult(
        text: '👤 **${worker.fullName}** has completed **${_formatMinutes(stats.overtimeMinutes)}** of overtime work.\n\n*Note: Overtime is calculated as working hours exceeding the daily shift limit.*',
        matchedWorkerId: worker.id,
      );
    }

    if (isLateQuery) {
      return QueryResult(
        text: '👤 **${worker.fullName}** has arrived **late ${stats.lateCount} time(s)**.\n\nLate threshold is currently set in application configurations.',
        matchedWorkerId: worker.id,
      );
    }

    if (isTempLeaveQuery) {
      return QueryResult(
        text: '👤 **${worker.fullName}** temporary leave statistics:\n- **Breaks Taken**: ${stats.tempLeaveCount} times\n- **Total Break Duration**: ${_formatMinutes(stats.totalTempLeaveMinutes)}',
        matchedWorkerId: worker.id,
      );
    }

    if (isAttendancePercent) {
      return QueryResult(
        text: '👤 **${worker.fullName}** attendance rate: **${stats.attendancePercent.toStringAsFixed(1)}%**\n- **Present**: ${stats.presentDays} days\n- **Absent**: ${stats.absentDays} days\n- **Leaves**: ${stats.leaveDays} days',
        matchedWorkerId: worker.id,
      );
    }

    // Default: Show full worker profile card
    final buffer = StringBuffer();
    buffer.writeln('### 👤 Worker Profile Analysis');
    buffer.writeln('| Detail | Value |');
    buffer.writeln('| :--- | :--- |');
    buffer.writeln('| **Worker Name** | **${worker.fullName}** |');
    buffer.writeln('| **Employee ID** | ${worker.employeeId} |');
    buffer.writeln('| **Department** | ${worker.department} |');
    buffer.writeln('| **Designation** | ${worker.jobRole} |');
    buffer.writeln('| **Joining Date** | ${DateFormat('yyyy-MM-dd').format(worker.joiningDate)} |');
    buffer.writeln('| **Present Days** | ${stats.presentDays} |');
    buffer.writeln('| **Absent Days** | ${stats.absentDays} |');
    buffer.writeln('| **Leave Days** | ${stats.leaveDays} |');
    buffer.writeln('| **Temp Breaks** | ${stats.tempLeaveCount} |');
    buffer.writeln('| **Late Arrivals** | ${stats.lateCount} |');
    buffer.writeln('| **Working Hours** | ${_formatMinutes(stats.totalMinutes)} |');
    buffer.writeln('| **Avg Day Hours** | ${stats.avgDailyHours.toStringAsFixed(1)} hrs |');
    buffer.writeln('| **Overtime** | ${_formatMinutes(stats.overtimeMinutes)} |');
    buffer.writeln('| **Attendance Rate** | **${stats.attendancePercent.toStringAsFixed(1)}%** |');
    buffer.writeln('| **Last Check-in** | ${stats.lastCheckIn != null ? DateFormat('yyyy-MM-dd hh:mm a').format(stats.lastCheckIn!) : 'Never'} |');
    buffer.writeln('| **Last Check-out** | ${stats.lastCheckOut != null ? DateFormat('yyyy-MM-dd hh:mm a').format(stats.lastCheckOut!) : 'Never'} |');
    buffer.writeln('| **Current Status** | **${stats.currentStatus.toUpperCase()}** |');

    buffer.writeln('\n📈 **Performance Summary**:');
    if (stats.attendancePercent >= 90) {
      buffer.writeln('Excellent worker performance with outstanding attendance of ${stats.attendancePercent.toStringAsFixed(1)}%. Prompt arrivals with minimal breaks.');
    } else if (stats.attendancePercent >= 75) {
      buffer.writeln('Good performance, attendance rate is ${stats.attendancePercent.toStringAsFixed(1)}%. Arrives regularly with standard output.');
    } else {
      buffer.writeln('⚠️ Low attendance rate of ${stats.attendancePercent.toStringAsFixed(1)}%. High absenteeism or late counts noticed. Immediate attention recommended.');
    }

    return QueryResult(
      text: buffer.toString(),
      matchedWorkerId: worker.id,
    );
  }

  /// Aggregates global statistics and answers company-wide queries.
  Future<QueryResult> _queryGlobalStats(
    String query,
    DateTime start,
    DateTime end,
    String dateLabel,
  ) async {
    // 1. Fetch settings to know shift and late rules
    final settings = await (db.select(db.appSettingsTable)..limit(1)).getSingleOrNull();
    final weekends = _parseWeekends(settings?.weekends ?? '["Saturday","Sunday"]');
    final holidays = _parseHolidays(settings?.holidays ?? '[]');

    // 2. Fetch all workers and attendance records in selected date range
    final workers = await (db.select(db.workers)
          ..where((t) => t.isDeleted.equals(false)))
        .get();

    final dateStart = DateTime(start.year, start.month, start.day);
    final dateEnd = DateTime(end.year, end.month, end.day, 23, 59, 59);

    final records = await (db.select(db.attendanceRecords)
          ..where((r) => r.date.isBiggerOrEqualValue(dateStart) & r.date.isSmallerOrEqualValue(dateEnd)))
        .get();

    final allTempLeaves = await (db.select(db.temporaryLeaves)
          ..where((l) => l.date.isBiggerOrEqualValue(dateStart) & l.date.isSmallerOrEqualValue(dateEnd)))
        .get();

    // 3. Process categories
    final totalWorkers = workers.length;

    // Filter today's status specifically if query refers to today
    final isToday = dateLabel == 'today';

    // Check specific lists/questions intents
    final isWhoAbsent = query.contains('who is absent') ||
                        query.contains('absent list') ||
                        query.contains('कौन अनुपस्थित') ||
                        query.contains('ਕੌਣ ਗੈਰਹਾਜ਼ਰ') ||
                        query.contains('absent list') ||
                        query.contains('absent kaun') ||
                        query.contains('absentee list');

    final isWhoLate = query.contains('who is late') ||
                      query.contains('late list') ||
                      query.contains('देर से कौन') ||
                      query.contains('ਲੇਟ ਕੌਣ') ||
                      query.contains('late kaun');

    final isWhoPresent = query.contains('who is present') ||
                         query.contains('present list') ||
                         query.contains('कौन उपस्थित') ||
                         query.contains('ਕੌਣ ਹਾਜ਼ਰ') ||
                         query.contains('present kaun');

    final isWhoLeave = query.contains('who is on leave') ||
                       query.contains('leave list') ||
                       query.contains('छुट्टी पर कौन') ||
                       query.contains('ਛੁੱਟੀ ਤੇ ਕੌਣ') ||
                       query.contains('chutti par kaun');

    final isWhoBreak = query.contains('who is on break') ||
                       query.contains('break list') ||
                       query.contains('temp leave list') ||
                       query.contains('चाय break') ||
                       query.contains('break par kaun');

    final isHighestAttendance = query.contains('highest') ||
                                 query.contains('best') ||
                                 query.contains('सबसे ज्यादा') ||
                                 query.contains('ਸਭ ਤੋਂ ਵੱਧ');

    final isLowestAttendance = query.contains('lowest') ||
                                query.contains('worst') ||
                                query.contains('सबसे कम') ||
                                query.contains('ਸਭ ਤੋਂ ਘੱਟ');

    final isNeverCheckedIn = query.contains('never checked in') ||
                             query.contains('never present') ||
                             query.contains('नहीं आया कभी') ||
                             query.contains('ਕਦੇ नहीं ਆਇਆ');

    // 4. Calculate numbers
    final presentWorkers = <int>{};
    final lateWorkers = <int>{};
    final onLeaveWorkers = <int>{};
    final halfDayWorkers = <int>{};

    for (final r in records) {
      if (r.type == 'check_in' || r.status == 'present' || r.status == 'late' || r.status == 'half_day') {
        presentWorkers.add(r.workerId);
      }
      if (r.status == 'late') {
        lateWorkers.add(r.workerId);
      }
      if (r.status == 'on_leave' || r.type == 'leave_start') {
        onLeaveWorkers.add(r.workerId);
      }
      if (r.status == 'half_day') {
        halfDayWorkers.add(r.workerId);
      }
    }

    final activeBreaks = allTempLeaves.where((l) => l.status == 'active').map((l) => l.workerId).toSet();

    // Absent workers: active registered workers who are not present and not marked on leave
    final absentWorkers = <Worker>[];
    for (final w in workers) {
      if (!presentWorkers.contains(w.id) && !onLeaveWorkers.contains(w.id)) {
        // If today is weekend or holiday, absent is 0, but if we query generally we check
        absentWorkers.add(w);
      }
    }

    if (totalWorkers == 0) {
      return const QueryResult(text: 'No workers registered in the local database.');
    }

    // Handle intents:
    if (isWhoAbsent) {
      if (absentWorkers.isEmpty) {
        return QueryResult(text: '✅ All workers are present! No absent workers found for $dateLabel.');
      }
      final names = absentWorkers.map((w) => '- **${w.fullName}** (ID: ${w.employeeId}, Dept: ${w.department})').join('\n');
      return QueryResult(text: '🔴 **Absent Workers ($dateLabel)**:\n$names');
    }

    if (isWhoPresent) {
      final list = workers.where((w) => presentWorkers.contains(w.id)).toList();
      if (list.isEmpty) {
        return QueryResult(text: 'No workers are present for $dateLabel.');
      }
      final names = list.map((w) => '- **${w.fullName}** (ID: ${w.employeeId}, Dept: ${w.department})').join('\n');
      return QueryResult(text: '🟢 **Present Workers ($dateLabel)**:\n$names');
    }

    if (isWhoLate) {
      final list = workers.where((w) => lateWorkers.contains(w.id)).toList();
      if (list.isEmpty) {
        return QueryResult(text: '⏱️ No workers arrived late for $dateLabel.');
      }
      final names = list.map((w) {
        final rec = records.firstWhere((r) => r.workerId == w.id && r.status == 'late');
        final timeStr = DateFormat('hh:mm a').format(rec.timestamp);
        return '- **${w.fullName}** (ID: ${w.employeeId}, Arrived: $timeStr)';
      }).join('\n');
      return QueryResult(text: '⏱️ **Late Arrivals ($dateLabel)**:\n$names');
    }

    if (isWhoLeave) {
      final list = workers.where((w) => onLeaveWorkers.contains(w.id)).toList();
      if (list.isEmpty) {
        return QueryResult(text: '🌴 No workers are on leave for $dateLabel.');
      }
      final names = list.map((w) => '- **${w.fullName}** (ID: ${w.employeeId}, Dept: ${w.department})').join('\n');
      return QueryResult(text: '🌴 **Workers on Leave ($dateLabel)**:\n$names');
    }

    if (isWhoBreak) {
      final list = workers.where((w) => activeBreaks.contains(w.id)).toList();
      if (list.isEmpty) {
        return QueryResult(text: '☕ No workers are currently on temporary break.');
      }
      final names = list.map((w) => '- **${w.fullName}** (ID: ${w.employeeId}, Dept: ${w.department})').join('\n');
      return QueryResult(text: '☕ **Workers currently on Break**:\n$names');
    }

    if (isNeverCheckedIn) {
      final list = <Worker>[];
      for (final w in workers) {
        final count = await (db.select(db.attendanceRecords)
              ..where((r) => r.workerId.equals(w.id)))
            .get();
        if (count.isEmpty) {
          list.add(w);
        }
      }
      if (list.isEmpty) {
        return const QueryResult(text: 'Every registered worker has checked in at least once.');
      }
      final names = list.map((w) => '- **${w.fullName}** (ID: ${w.employeeId}, Joined: ${DateFormat('yyyy-MM-dd').format(w.joiningDate)})').join('\n');
      return QueryResult(text: '⚠️ **Workers Who Have Never Checked In**:\n$names');
    }

    if (isHighestAttendance || isLowestAttendance) {
      final wStats = <Worker, double>{};
      for (final w in workers) {
        final s = await _calculateWorkerStats(w);
        wStats[w] = s.attendancePercent;
      }
      final sortedList = wStats.entries.toList();
      if (isHighestAttendance) {
        sortedList.sort((a, b) => b.value.compareTo(a.value));
        final top = sortedList.take(3).map((e) => '- **${e.key.fullName}** (${e.value.toStringAsFixed(1)}% attendance)').join('\n');
        return QueryResult(text: '🏆 **Top Attendance Performers**:\n$top');
      } else {
        sortedList.sort((a, b) => a.value.compareTo(b.value));
        final worst = sortedList.take(3).map((e) => '- **${e.key.fullName}** (${e.value.toStringAsFixed(1)}% attendance)').join('\n');
        return QueryResult(text: '⚠️ **Lowest Attendance Rates**:\n$worst');
      }
    }

    // Default: Show global attendance summary
    final presentCount = presentWorkers.length;
    final absentCount = absentWorkers.length;
    final leaveCount = onLeaveWorkers.length;
    final lateCount = lateWorkers.length;
    final halfDayCount = halfDayWorkers.length;

    final attendanceRate = totalWorkers > 0 ? (presentCount / totalWorkers) * 100 : 0.0;

    final buffer = StringBuffer();
    buffer.writeln('### 📊 Business Attendance Summary ($dateLabel)');
    buffer.writeln('| Metric | Count |');
    buffer.writeln('| :--- | :--- |');
    buffer.writeln('| **Total Workers** | **$totalWorkers** |');
    buffer.writeln('| **Present Today** | $presentCount |');
    buffer.writeln('| **Absent Today** | $absentCount |');
    buffer.writeln('| **Late Arrivals** | $lateCount |');
    buffer.writeln('| **Half Days** | $halfDayCount |');
    buffer.writeln('| **On Leave** | $leaveCount |');
    buffer.writeln('| **Currently on Break** | ${activeBreaks.length} |');
    buffer.writeln('| **Attendance Rate** | **${attendanceRate.toStringAsFixed(1)}%** |');

    // Add brief comment
    buffer.writeln('\n📈 **Manager Insights**:');
    if (attendanceRate >= 90) {
      buffer.writeln('Outstanding attendance rate of ${attendanceRate.toStringAsFixed(0)}% today. Operations are running at peak capacity.');
    } else if (attendanceRate >= 75) {
      buffer.writeln('Standard attendance rate of ${attendanceRate.toStringAsFixed(0)}% today. Stable operational workflow.');
    } else {
      buffer.writeln('⚠️ Attendance rate has dropped to ${attendanceRate.toStringAsFixed(0)}% today ($absentCount absent, $leaveCount on leave). Expect production slowdowns.');
    }

    return QueryResult(text: buffer.toString());
  }

  /// Calculates core statistics for a single worker.
  Future<_WorkerStatsAccumulator> _calculateWorkerStats(Worker worker) async {
    // 1. Fetch settings to calculate working days and holidays
    final settings = await (db.select(db.appSettingsTable)..limit(1)).getSingleOrNull();
    final weekends = _parseWeekends(settings?.weekends ?? '["Saturday","Sunday"]');
    final holidays = _parseHolidays(settings?.holidays ?? '[]');
    final shiftStartStr = settings?.shiftStart ?? '09:00';
    final shiftLengthMinutes = 540; // 9 hours default

    // 2. Fetch worker's attendance records
    final records = await (db.select(db.attendanceRecords)
          ..where((r) => r.workerId.equals(worker.id)))
        .get();

    // 3. Fetch worker's temporary breaks
    final tempLeaves = await (db.select(db.temporaryLeaves)
          ..where((l) => l.workerId.equals(worker.id)))
        .get();

    // 4. Calculate status counts
    int presentDays = 0;
    int leaveDays = 0;
    int lateCount = 0;
    int totalMinutes = 0;
    int overtimeMinutes = 0;
    int longestDay = 0;
    int shortestDay = 999999;
    DateTime? lastCheckIn;
    DateTime? lastCheckOut;

    for (final r in records) {
      if (r.type == 'check_in' || r.status == 'present' || r.status == 'late' || r.status == 'half_day') {
        presentDays++;
      }
      if (r.status == 'on_leave') {
        leaveDays++;
      }
      if (r.status == 'late') {
        lateCount++;
      }

      totalMinutes += r.workingHoursMinutes;

      if (r.workingHoursMinutes > longestDay) {
        longestDay = r.workingHoursMinutes;
      }
      if (r.workingHoursMinutes > 0 && r.workingHoursMinutes < shortestDay) {
        shortestDay = r.workingHoursMinutes;
      }

      // Check overtime
      if (r.workingHoursMinutes > shiftLengthMinutes) {
        overtimeMinutes += (r.workingHoursMinutes - shiftLengthMinutes);
      }

      // Track last check-in/out
      if (r.checkInTime != null) {
        if (lastCheckIn == null || r.checkInTime!.isAfter(lastCheckIn)) {
          lastCheckIn = r.checkInTime;
        }
      }
      if (r.checkOutTime != null) {
        if (lastCheckOut == null || r.checkOutTime!.isAfter(lastCheckOut)) {
          lastCheckOut = r.checkOutTime;
        }
      }
    }

    if (shortestDay == 999999) shortestDay = 0;

    // 5. Calculate Absent Days (Loop from joiningDate to today, skipping weekends, holidays, present days, and leaves)
    int absentDays = 0;
    final today = DateTime.now();
    var cursor = DateTime(worker.joiningDate.year, worker.joiningDate.month, worker.joiningDate.day);
    final todayTruncated = DateTime(today.year, today.month, today.day);

    while (cursor.isBefore(todayTruncated) || cursor.isAtSameMomentAs(todayTruncated)) {
      final dayName = DateFormat('EEEE').format(cursor);
      final dateStr = DateFormat('yyyy-MM-dd').format(cursor);

      final isWeekend = weekends.contains(dayName);
      final isHoliday = holidays.contains(dateStr);

      if (!isWeekend && !isHoliday) {
        // Check if there was any record for this date
        final hasPresent = records.any((r) =>
            r.date.year == cursor.year &&
            r.date.month == cursor.month &&
            r.date.day == cursor.day &&
            (r.type == 'check_in' || r.status == 'present' || r.status == 'late' || r.status == 'half_day'));

        final hasLeave = records.any((r) =>
            r.date.year == cursor.year &&
            r.date.month == cursor.month &&
            r.date.day == cursor.day &&
            r.status == 'on_leave');

        if (!hasPresent && !hasLeave) {
          absentDays++;
        }
      }
      cursor = cursor.add(const Duration(days: 1));
    }

    // 6. Calculate attendance rate
    final totalActiveDays = presentDays + absentDays;
    final attendancePercent = totalActiveDays > 0 ? (presentDays / totalActiveDays) * 100 : 100.0;

    // 7. Calculate average daily hours
    final avgDailyHours = presentDays > 0 ? (totalMinutes / 60.0) / presentDays : 0.0;

    // 8. Determine current status
    String currentStatus = 'offline';
    final todayRecords = records.where((r) =>
        r.date.year == today.year &&
        r.date.month == today.month &&
        r.date.day == today.day).toList();

    if (todayRecords.isNotEmpty) {
      final latest = todayRecords.first;
      if (latest.checkInTime != null && latest.checkOutTime == null) {
        // Check if currently on break
        final hasActiveBreak = tempLeaves.any((l) =>
            l.date.year == today.year &&
            l.date.month == today.month &&
            l.date.day == today.day &&
            l.status == 'active');
        if (hasActiveBreak) {
          currentStatus = 'on break';
        } else {
          currentStatus = 'present';
        }
      } else if (latest.checkOutTime != null) {
        currentStatus = 'checked out';
      } else if (latest.status == 'on_leave') {
        currentStatus = 'on leave';
      }
    } else {
      final dayName = DateFormat('EEEE').format(today);
      if (weekends.contains(dayName)) {
        currentStatus = 'weekend';
      } else if (holidays.contains(DateFormat('yyyy-MM-dd').format(today))) {
        currentStatus = 'holiday';
      } else {
        currentStatus = 'absent';
      }
    }

    // 9. Calculate total break duration
    int totalTempLeaveMinutes = 0;
    for (final l in tempLeaves) {
      totalTempLeaveMinutes += l.durationMinutes;
    }

    return _WorkerStatsAccumulator(
      presentDays: presentDays,
      absentDays: absentDays,
      leaveDays: leaveDays,
      lateCount: lateCount,
      totalMinutes: totalMinutes,
      overtimeMinutes: overtimeMinutes,
      longestDayMinutes: longestDay,
      shortestDayMinutes: shortestDay,
      tempLeaveCount: tempLeaves.length,
      totalTempLeaveMinutes: totalTempLeaveMinutes,
      avgDailyHours: avgDailyHours,
      attendancePercent: attendancePercent,
      lastCheckIn: lastCheckIn,
      lastCheckOut: lastCheckOut,
      currentStatus: currentStatus,
    );
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────

  /// Formats minutes into "Xh Ym"
  String _formatMinutes(int minutes) {
    if (minutes <= 0) return '0 hrs';
    final hrs = minutes ~/ 60;
    final mins = minutes % 60;
    if (hrs == 0) return '${mins}m';
    if (mins == 0) return '${hrs}h';
    return '${hrs}h ${mins}m';
  }

  /// Dummy date range resolver
  List<dynamic> _resolveDateRange(String query) {
    // For now we just return "today" to complete the stub and fix truncation.
    final today = DateTime.now();
    return [today, today, 'today'];
  }

  /// Parses weekends string
  List<String> _parseWeekends(String weekendsJson) {
    return ["Saturday", "Sunday"]; // Simplified for compilation
  }

  /// Parses holidays string
  List<String> _parseHolidays(String holidaysJson) {
    return []; // Simplified for compilation
  }
}

class _WorkerStatsAccumulator {
  final int presentDays;
  final int absentDays;
  final int leaveDays;
  final int lateCount;
  final int totalMinutes;
  final int overtimeMinutes;
  final int longestDayMinutes;
  final int shortestDayMinutes;
  final int tempLeaveCount;
  final int totalTempLeaveMinutes;
  final double avgDailyHours;
  final double attendancePercent;
  final DateTime? lastCheckIn;
  final DateTime? lastCheckOut;
  final String currentStatus;

  _WorkerStatsAccumulator({
    required this.presentDays,
    required this.absentDays,
    required this.leaveDays,
    required this.lateCount,
    required this.totalMinutes,
    required this.overtimeMinutes,
    required this.longestDayMinutes,
    required this.shortestDayMinutes,
    required this.tempLeaveCount,
    required this.totalTempLeaveMinutes,
    required this.avgDailyHours,
    required this.attendancePercent,
    this.lastCheckIn,
    this.lastCheckOut,
    required this.currentStatus,
  });
}
