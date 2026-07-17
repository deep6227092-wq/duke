import 'package:drift/drift.dart';

part 'database.g.dart';

class Workers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get fullName => text()();
  TextColumn get employeeId => text()();
  TextColumn get department => text()();
  TextColumn get jobRole => text()();
  DateTimeColumn get joiningDate => dateTime()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
}

class AttendanceRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get workerId => integer()();
  DateTimeColumn get date => dateTime()();
  DateTimeColumn get timestamp => dateTime()();
  TextColumn get type => text()();
  TextColumn get status => text()();
  DateTimeColumn get checkInTime => dateTime().nullable()();
  DateTimeColumn get checkOutTime => dateTime().nullable()();
  IntColumn get workingHoursMinutes => integer().withDefault(const Constant(0))();
}

class TemporaryLeaves extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get workerId => integer()();
  DateTimeColumn get date => dateTime()();
  TextColumn get status => text()();
  IntColumn get durationMinutes => integer().withDefault(const Constant(0))();
}

class AppSettingsTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get weekends => text().withDefault(const Constant('["Saturday","Sunday"]'))();
  TextColumn get holidays => text().withDefault(const Constant('[]'))();
  TextColumn get shiftStart => text().withDefault(const Constant('09:00'))();
}

@DriftDatabase(tables: [Workers, AttendanceRecords, TemporaryLeaves, AppSettingsTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;
}
