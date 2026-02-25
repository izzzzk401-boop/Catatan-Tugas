import 'package:hive_flutter/hive_flutter.dart';

part 'task_model.g.dart';

@HiveType(typeId: 0)
class Task {
  @HiveField(0)
  String title;

  @HiveField(1)
  String date;

  @HiveField(2)
  bool isDone;

  @HiveField(3)
  DateTime? completedTime;

  Task({
    required this.title,
    required this.date,
    this.isDone = false,
    this.completedTime,
  });
}
