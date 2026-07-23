import 'package:isar/isar.dart';

part 'attendance.g.dart';

@collection
class Attendance {
  Id id = Isar.autoIncrement;

  @Index()
  late String workerId;

  @Index()
  late DateTime date;

  DateTime? checkInTime;
  DateTime? checkOutTime;

  double? faceConfidence;
  String? status; // Present, Absent, Late, Half Day
}
