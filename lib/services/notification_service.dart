import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../domain/entities/task_entity.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const int _persistentId = 1001;
  static const int _alertId = 1002;
  static const String _channelId = 'daily_focus_locked';
  static const String _alertChannelId = 'daily_focus_alerts';

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(
      const InitializationSettings(android: androidInit),
    );

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    await android?.createNotificationChannel(
      const AndroidNotificationChannel(
        _channelId,
        'Daily Tasks',
        description: 'Your daily tasks - always visible',
        importance: Importance.low,
        playSound: false,
        enableVibration: false,
        showBadge: false,
      ),
    );

    await android?.createNotificationChannel(
      const AndroidNotificationChannel(
        _alertChannelId,
        'Task Alerts',
        importance: Importance.high,
      ),
    );

    _initialized = true;
  }

  Future<void> showPersistentTaskNotification(List<TaskEntity> tasks) async {
    if (!_initialized) await initialize();

    final completed = tasks.where((t) => t.isCompleted).length;
    final total = tasks.length;
    final pending = tasks.where((t) => t.isPending).length;

    final String title = total == 0
        ? '📋 Daily Focus — No tasks yet'
        : pending == 0
            ? '🎉 All tasks done! ($completed/$total)'
            : '📋 $completed/$total tasks done';

    final String body = total == 0
        ? 'Tap to add your first task'
        : pending > 0
            ? '$pending task${pending > 1 ? 's' : ''} remaining today'
            : 'Amazing work today!';

    final List<String> lines = tasks.map((t) {
      if (t.isCompleted) return '✅  ${t.title}';
      if (t.isFailed)   return '❌  ${t.title}';
      return                    '⬜  ${t.title}';
    }).toList();

    await _plugin.show(
      _persistentId,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          'Daily Tasks',
          importance: Importance.low,
          priority: Priority.low,
          ongoing: true,
          autoCancel: false,
          showWhen: false,
          playSound: false,
          enableVibration: false,
          // This is the key flag that prevents dismissal
          // even without a foreground service on most devices
          onlyAlertOnce: true,
          styleInformation: lines.isEmpty
              ? null
              : InboxStyleInformation(
                  lines,
                  contentTitle: title,
                  summaryText: body,
                ),
        ),
      ),
    );
  }

  Future<void> showMidnightFailureNotification(
      List<TaskEntity> failedTasks) async {
    if (!_initialized) await initialize();
    final count = failedTasks.length;
    final lines = failedTasks.map((t) => '❌  ${t.title}').toList();
    await _plugin.show(
      _alertId,
      '😞 $count task${count > 1 ? 's' : ''} not completed',
      'You missed some goals. Try again tomorrow!',
      NotificationDetails(
        android: AndroidNotificationDetails(
          _alertChannelId,
          'Task Alerts',
          importance: Importance.high,
          priority: Priority.high,
          styleInformation: InboxStyleInformation(
            lines,
            contentTitle: "Today's incomplete tasks",
            summaryText: '$count failed',
          ),
        ),
      ),
    );
  }

  Future<void> showMidnightSuccessNotification() async {
    if (!_initialized) await initialize();
    await _plugin.show(
      _alertId,
      '🏆 Perfect Day!',
      'You completed every goal today!',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _alertChannelId,
          'Task Alerts',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }

  Future<void> cancelPersistentNotification() async {
    await _plugin.cancel(_persistentId);
  }

  Future<void> requestPermissions() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
  }
}