// lib/domain/entities/task_entity.dart

enum TaskStatus { pending, completed, failed }

class TaskEntity {
  final String id;
  final String title;
  final TaskStatus status;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String dayKey; // Format: "yyyy-MM-dd"

  const TaskEntity({
    required this.id,
    required this.title,
    required this.status,
    required this.createdAt,
    this.completedAt,
    required this.dayKey,
  });

  bool get isCompleted => status == TaskStatus.completed;
  bool get isFailed => status == TaskStatus.failed;
  bool get isPending => status == TaskStatus.pending;

  TaskEntity copyWith({
    String? id,
    String? title,
    TaskStatus? status,
    DateTime? createdAt,
    DateTime? completedAt,
    String? dayKey,
  }) {
    return TaskEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      dayKey: dayKey ?? this.dayKey,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is TaskEntity && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
