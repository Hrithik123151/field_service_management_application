import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();

  static final NotificationService instance =
  NotificationService._();

  final FlutterLocalNotificationsPlugin
  _notifications =
  FlutterLocalNotificationsPlugin();



  Future<void> initialize() async {
    tz.initializeTimeZones();

    const androidSettings =
    AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const initializationSettings =
    InitializationSettings(
      android: androidSettings,
    );

    await _notifications.initialize(
      initializationSettings,
    );

    await _requestPermission();
  }



  Future<void> _requestPermission() async {
    final android =
    _notifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    await android?.requestNotificationsPermission();
  }



  Future<void> showNewJobNotification({
    required int jobId,
    required String title,
  }) async {
    const details = AndroidNotificationDetails(
      'new_jobs',
      'New Jobs',
      channelDescription:
      'Notifications for newly assigned jobs',
      importance: Importance.high,
      priority: Priority.high,
    );

    await _notifications.show(
      jobId,
      'New Job Assigned',
      title,
      const NotificationDetails(
        android: details,
      ),
    );
  }



  Future<void> showSyncCompleteNotification({
    required int syncedJobs,
  }) async {
    const details = AndroidNotificationDetails(
      'sync',
      'Synchronization',
      channelDescription:
      'Notifications when offline data synchronization completes',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );

    await _notifications.show(
      9000,
      'Sync Completed',
      '$syncedJobs job(s) synchronized successfully.',
      const NotificationDetails(
        android: details,
      ),
    );
  }



  Future<void> scheduleDeadlineNotification({
    required int jobId,
    required String title,
    required DateTime deadline,
  }) async {
    final scheduledDate =
    tz.TZDateTime.from(
      deadline,
      tz.local,
    );

    if (scheduledDate.isBefore(
      tz.TZDateTime.now(tz.local),
    )) {
      return;
    }

    const details = AndroidNotificationDetails(
      'job_deadlines',
      'Job Deadlines',
      channelDescription:
      'Notifications for job deadlines',
      importance: Importance.high,
      priority: Priority.high,
    );

    await _notifications.zonedSchedule(
      jobId + 10000,
      'Job Deadline',
      title,
      scheduledDate,
      const NotificationDetails(
        android: details,
      ),
      androidScheduleMode:
      AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }



  Future<void> cancelDeadline(
      int jobId,
      ) async {
    await _notifications.cancel(
      jobId + 10000,
    );
  }


  Future<void> cancelAll() async {
    await _notifications.cancelAll();
  }
}