// lib/data/datasources/task_local_datasource.dart
import 'package:hive_flutter/hive_flutter.dart';
import '../models/task_model.dart';
import '../../domain/entities/task_entity.dart';

abstract class TaskLocalDatasource {
  Future<List<TaskModel>> getTasksByDay(String dayKey);
  Future<List<TaskModel>> getAllTasks();
  Future<void> saveTask(TaskModel task);
  Future<void> updateTask(TaskModel task);
  Future<void> deleteTask(String id);
  Future<void> markAllPendingAsFailed(String dayKey);
  Future<List<String>> getAllDayKeys();
}

class TaskLocalDatasourceImpl implements TaskLocalDatasource {
  static const String _boxName = 'tasks';

  Future<Box<TaskModel>> get _box async {
    if (!Hive.isBoxOpen(_boxName)) {
      return await Hive.openBox<TaskModel>(_boxName);
    }
    return Hive.box<TaskModel>(_boxName);
  }

  @override
  Future<List<TaskModel>> getTasksByDay(String dayKey) async {
    final box = await _box;
    return box.values.where((task) => task.dayKey == dayKey).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  @override
  Future<List<TaskModel>> getAllTasks() async {
    final box = await _box;
    return box.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<void> saveTask(TaskModel task) async {
    final box = await _box;
    await box.put(task.id, task);
  }

  @override
  Future<void> updateTask(TaskModel task) async {
    final box = await _box;
    await box.put(task.id, task);
  }

  @override
  Future<void> deleteTask(String id) async {
    final box = await _box;
    await box.delete(id);
  }

  @override
  Future<void> markAllPendingAsFailed(String dayKey) async {
    final box = await _box;
    final tasks = box.values.where(
      (t) => t.dayKey == dayKey && t.statusIndex == TaskStatus.pending.index,
    ).toList();

    for (final task in tasks) {
      task.statusIndex = TaskStatus.failed.index;
      await task.save();
    }
  }

  @override
  Future<List<String>> getAllDayKeys() async {
    final box = await _box;
    return box.values.map((t) => t.dayKey).toSet().toList()
      ..sort((a, b) => b.compareTo(a));
  }
}
