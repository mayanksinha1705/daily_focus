// lib/data/repositories/task_repository_impl.dart
import 'package:uuid/uuid.dart';
import '../../domain/entities/task_entity.dart';
import '../datasources/task_local_datasource.dart';
import '../models/task_model.dart';

abstract class TaskRepository {
  Future<List<TaskEntity>> getTasksForToday();
  Future<List<TaskEntity>> getTasksByDay(String dayKey);
  Future<Map<String, List<TaskEntity>>> getTaskHistory();
  Future<TaskEntity> addTask(String title, String dayKey);
  Future<TaskEntity> toggleTask(String id);
  Future<void> deleteTask(String id);
  Future<void> failAllPendingForDay(String dayKey);
  Future<List<String>> getHistoryDayKeys();
}

class TaskRepositoryImpl implements TaskRepository {
  final TaskLocalDatasource _datasource;
  final _uuid = const Uuid();

  TaskRepositoryImpl(this._datasource);

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  @override
  Future<List<TaskEntity>> getTasksForToday() async {
    final models = await _datasource.getTasksByDay(_todayKey());
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<TaskEntity>> getTasksByDay(String dayKey) async {
    final models = await _datasource.getTasksByDay(dayKey);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<Map<String, List<TaskEntity>>> getTaskHistory() async {
    final allTasks = await _datasource.getAllTasks();
    final today = _todayKey();
    final Map<String, List<TaskEntity>> history = {};

    for (final model in allTasks) {
      if (model.dayKey == today) continue; // Exclude today from history
      history.putIfAbsent(model.dayKey, () => []).add(model.toEntity());
    }

    return history;
  }

  @override
  Future<TaskEntity> addTask(String title, String dayKey) async {
    final entity = TaskEntity(
      id: _uuid.v4(),
      title: title,
      status: TaskStatus.pending,
      createdAt: DateTime.now(),
      dayKey: dayKey,
    );
    await _datasource.saveTask(TaskModel.fromEntity(entity));
    return entity;
  }

  @override
  Future<TaskEntity> toggleTask(String id) async {
    final allTasks = await _datasource.getAllTasks();
    final model = allTasks.firstWhere((t) => t.id == id);

    final newStatus = model.statusIndex == TaskStatus.completed.index
        ? TaskStatus.pending.index
        : TaskStatus.completed.index;

    model.statusIndex = newStatus;
    model.completedAt = newStatus == TaskStatus.completed.index
        ? DateTime.now()
        : null;

    await _datasource.updateTask(model);
    return model.toEntity();
  }

  @override
  Future<void> deleteTask(String id) async {
    await _datasource.deleteTask(id);
  }

  @override
  Future<void> failAllPendingForDay(String dayKey) async {
    await _datasource.markAllPendingAsFailed(dayKey);
  }

  @override
  Future<List<String>> getHistoryDayKeys() async {
    final keys = await _datasource.getAllDayKeys();
    final today = _todayKey();
    return keys.where((k) => k != today).toList();
  }
}
