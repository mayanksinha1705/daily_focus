// lib/data/models/task_model.dart
import 'package:hive/hive.dart';
import '../../domain/entities/task_entity.dart';

part 'task_model.g.dart';

@HiveType(typeId: 0)
class TaskModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String title;

  @HiveField(2)
  late int statusIndex; // 0=pending, 1=completed, 2=failed

  @HiveField(3)
  late DateTime createdAt;

  @HiveField(4)
  DateTime? completedAt;

  @HiveField(5)
  late String dayKey;

  TaskModel({
    required this.id,
    required this.title,
    required this.statusIndex,
    required this.createdAt,
    this.completedAt,
    required this.dayKey,
  });

  factory TaskModel.fromEntity(TaskEntity entity) {
    return TaskModel(
      id: entity.id,
      title: entity.title,
      statusIndex: entity.status.index,
      createdAt: entity.createdAt,
      completedAt: entity.completedAt,
      dayKey: entity.dayKey,
    );
  }

  TaskEntity toEntity() {
    return TaskEntity(
      id: id,
      title: title,
      status: TaskStatus.values[statusIndex],
      createdAt: createdAt,
      completedAt: completedAt,
      dayKey: dayKey,
    );
  }
}
