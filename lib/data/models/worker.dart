import 'package:isar/isar.dart';

part 'worker.g.dart';

@collection
class Worker {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String workerId;
  late String name;
  late String phone;
  late String department;
  late String designation;

  double? salary;
  DateTime? joiningDate;
  String? status; // Active, Inactive, Deleted

  List<double>? faceEmbedding;
  String? photoPath;
}
