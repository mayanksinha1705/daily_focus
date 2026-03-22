import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:workmanager/workmanager.dart' hide TaskStatus;
import '../data/datasources/task_local_datasource.dart';
import '../data/models/task_model.dart';
import '../domain/entities/task_entity.dart';
import 'notification_service.dart';
import '../core/utils/date_utils.dart';

const String kMidnightResetTask = 'midnight_reset_task';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    try {
      await Hive.initFlutter();
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(TaskModelAdapter());
      }
      final ds = TaskLocalDatasourceImpl();
      final ns = NotificationService();
      await ns.initialize();
      if (taskName == kMidnightResetTask) {
        await _doMidnightReset(ds, ns, inputData);
      }
    } catch (e) {
      debugPrint('[WM] $e');
    }
    return true;
  });
}

Future<void> _doMidnightReset(
  TaskLocalDatasourceImpl ds,
  NotificationService ns,
  Map<String, dynamic>? data,
) async {
  final day = data?['dayKey'] as String? ?? AppDateUtils.yesterday();
  final tasks = await ds.getTasksByDay(day);
  final failed = tasks
      .where((t) => t.statusIndex == TaskStatus.pending.index)
      .toList();
  await ds.markAllPendingAsFailed(day);
  if (failed.isEmpty) {
    final done =
        tasks.where((t) => t.statusIndex == TaskStatus.completed.index).toList();
    if (done.isNotEmpty) await ns.showMidnightSuccessNotification();
  } else {
    await ns.showMidnightFailureNotification(
        failed.map((t) => t.toEntity()).toList());
  }
  await ns.cancelPersistentNotification();
}

@pragma('vm:entry-point')
Future<bool> onIosBackground(ServiceInstance service) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  return true;
}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();
  try {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TaskModelAdapter());
    }
    final ds = TaskLocalDatasourceImpl();
    final ns = NotificationService();
    await ns.initialize();

    // Show initial notification
    final tasks = await ds.getTasksByDay(AppDateUtils.todayKey());
    await ns.showPersistentTaskNotification(tasks.map((t) => t.toEntity()).toList());

    // Listen for update trigger from UI
    service.on('update').listen((_) async {
      try {
        final tasks = await ds.getTasksByDay(AppDateUtils.todayKey());
        await ns.showPersistentTaskNotification(
            tasks.map((t) => t.toEntity()).toList());
      } catch (e) {
        debugPrint('[BGS] update: $e');
      }
    });

    service.on('stop').listen((_) => service.stopSelf());

    // Check midnight every minute
    Timer.periodic(const Duration(minutes: 1), (_) async {
      final now = DateTime.now();
      if (now.hour == 0 && now.minute == 0) {
        final yesterday =
            AppDateUtils.keyFromDate(now.subtract(const Duration(days: 1)));
        await _doMidnightReset(ds, ns, {'dayKey': yesterday});
      }
    });
  } catch (e) {
    debugPrint('[BGS] onStart: $e');
  }
}

class BackgroundServiceManager {
  static Future<void> initialize() async {
    try {
      await Workmanager().initialize(callbackDispatcher, isInDebugMode: false);
      final now = DateTime.now();
      final midnight = DateTime(now.year, now.month, now.day + 1);
      await Workmanager().registerOneOffTask(
        'midnight_${AppDateUtils.todayKey()}',
        kMidnightResetTask,
        initialDelay: midnight.difference(now),
        existingWorkPolicy: ExistingWorkPolicy.replace,
        inputData: {'dayKey': AppDateUtils.todayKey()},
        constraints: Constraints(networkType: NetworkType.notRequired),
      );
    } catch (e) {
      debugPrint('[WM] $e');
    }

    try {
      final service = FlutterBackgroundService();
      await service.configure(
        androidConfiguration: AndroidConfiguration(
          onStart: onStart,
          // FOREGROUND mode = system treats it as critical service
          // This is what makes ongoing:true actually work
          isForegroundMode: true,
          autoStart: true,
          autoStartOnBoot: true,
          initialNotificationTitle: 'Daily Focus',
          initialNotificationContent: 'Keeping your tasks in sync...',
          foregroundServiceNotificationId: 2000,
        ),
        iosConfiguration: IosConfiguration(
          autoStart: false,
          onForeground: onStart,
          onBackground: onIosBackground,
        ),
      );
      final running = await service.isRunning();
      if (!running) await service.startService();
    } catch (e) {
      debugPrint('[BGS] $e');
    }
  }

  static void triggerUpdate() {
    try {
      FlutterBackgroundService().invoke('update');
    } catch (e) {
      debugPrint('[BGS] trigger: $e');
    }
  }
}