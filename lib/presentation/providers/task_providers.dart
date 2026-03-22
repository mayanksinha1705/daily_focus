import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/task_local_datasource.dart';
import '../../data/repositories/task_repository_impl.dart';
import '../../domain/entities/task_entity.dart';
import '../../core/utils/date_utils.dart';
import '../../services/notification_service.dart';
import '../../services/background_service.dart';

final taskDatasourceProvider = Provider<TaskLocalDatasource>((ref) {
  return TaskLocalDatasourceImpl();
});

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepositoryImpl(ref.watch(taskDatasourceProvider));
});

final todayTasksProvider =
    AsyncNotifierProvider<TodayTasksNotifier, List<TaskEntity>>(
  TodayTasksNotifier.new,
);

class TodayTasksNotifier extends AsyncNotifier<List<TaskEntity>> {
  @override
  Future<List<TaskEntity>> build() async {
    final tasks = await ref.watch(taskRepositoryProvider).getTasksForToday();
    // Show notification on initial load
    NotificationService().showPersistentTaskNotification(tasks);
    return tasks;
  }

  Future<void> addTask(String title) async {
    await ref.read(taskRepositoryProvider).addTask(title, AppDateUtils.todayKey());
    await _refresh();
  }

  Future<void> toggleTask(String id) async {
    await ref.read(taskRepositoryProvider).toggleTask(id);
    await _refresh();
  }

  Future<void> deleteTask(String id) async {
    await ref.read(taskRepositoryProvider).deleteTask(id);
    await _refresh();
  }

  Future<void> _refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(taskRepositoryProvider).getTasksForToday(),
    );
    // Update notification whenever tasks change
    final tasks = state.valueOrNull ?? [];
    await NotificationService().showPersistentTaskNotification(tasks);
    BackgroundServiceManager.triggerUpdate();
  }
}

final taskStatsProvider = Provider<TaskStats>((ref) {
  final tasksAsync = ref.watch(todayTasksProvider);
  return tasksAsync.when(
    data: TaskStats.fromTasks,
    loading: () => const TaskStats(total: 0, completed: 0, failed: 0),
    error: (_, __) => const TaskStats(total: 0, completed: 0, failed: 0),
  );
});

class TaskStats {
  final int total;
  final int completed;
  final int failed;

  const TaskStats({
    required this.total,
    required this.completed,
    required this.failed,
  });

  factory TaskStats.fromTasks(List<TaskEntity> tasks) {
    return TaskStats(
      total: tasks.length,
      completed: tasks.where((t) => t.isCompleted).length,
      failed: tasks.where((t) => t.isFailed).length,
    );
  }

  int get pending => total - completed - failed;
  double get completionRate => total == 0 ? 0 : completed / total;
  int get completionPercent => (completionRate * 100).round();
  bool get allDone => total > 0 && pending == 0 && failed == 0;
}

final historyProvider =
    FutureProvider<Map<String, List<TaskEntity>>>((ref) async {
  return await ref.watch(taskRepositoryProvider).getTaskHistory();
});

final historyDayTasksProvider =
    FutureProvider.family<List<TaskEntity>, String>((ref, dayKey) async {
  return await ref.watch(taskRepositoryProvider).getTasksByDay(dayKey);
});