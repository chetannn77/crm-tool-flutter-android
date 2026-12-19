import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../domain/models/crm_models.dart';
import '../domain/services/reminder_engine.dart';

class NotificationService {
  NotificationService({this._noop = false});
  static final NotificationService instance = NotificationService();

  final bool _noop;

  static const String _channelId = 'crm_followups_v1';
  static const String _channelName = 'Follow-Up Reminders';
  static const String _channelDescription =
      '3x daily and exact-time client follow-up reminders';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  void Function(String payload)? _onTap;

  Future<void> initialize({void Function(String payload)? onTap}) async {
    _onTap = onTap;
    if (_noop || _initialized) return;

    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
    }

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null && payload.isNotEmpty) {
          _onTap?.call(payload);
        }
      },
    );

    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.createNotificationChannel(
      const AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: _channelDescription,
        importance: Importance.high,
      ),
    );
    _initialized = true;
  }

  Future<bool> requestPermissions() async {
    if (_noop) return true;
    await initialize(onTap: _onTap);
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl == null) return true;
    final granted = await androidImpl.requestNotificationsPermission();
    return granted ?? true;
  }

  Future<bool> areNotificationsEnabled() async {
    if (_noop || kIsWeb) return false;
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return (await androidImpl?.areNotificationsEnabled()) ?? true;
  }

  Future<void> reconcile({
    required List<DealModel> deals,
    required Map<String, ClientModel> clientsById,
    required List<DealActivityModel> activities,
    required ReminderSchedule schedule,
    required String companyName,
    Map<String, String> localCleared = const {},
  }) async {
    if (_noop) return;
    await initialize(onTap: _onTap);
    if (!schedule.enabled) {
      await clearAll();
      return;
    }

    final planned = ReminderEngine.buildPlannedSchedule(
      deals: deals,
      clientsById: clientsById,
      activities: activities,
      schedule: schedule,
      now: DateTime.now(),
      companyName: companyName,
      localCleared: localCleared,
    );

    // Clear all previously scheduled items and re-apply cleanly so cleared/done deals vanish immediately.
    await _plugin.cancelAll();

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    for (final item in planned) {
      final tzDate = tz.TZDateTime.from(item.scheduledAt, tz.local);
      await _plugin.zonedSchedule(
        id: item.id,
        title: item.title,
        body: item.body,
        scheduledDate: tzDate,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: item.payload,
      );
    }
  }

  Future<void> cancelDealNotification(String dealId) async {
    if (_noop) return;
    await initialize(onTap: _onTap);
    await _plugin.cancel(id: ReminderEngine.dealNotificationId(dealId));
  }

  Future<void> clearAll() async {
    if (_noop) return;
    await initialize(onTap: _onTap);
    await _plugin.cancelAll();
  }

  Future<void> showTestNotification(String companyName) async {
    if (_noop) return;
    await initialize(onTap: _onTap);
    final granted = await requestPermissions();
    if (!granted) {
      throw const FormatException(
        'Allow CRM TOOL notifications in Android Settings.',
      );
    }
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
    await _plugin.show(
      id: 99,
      title: '${companyName.trim().isEmpty ? 'CRM TOOL' : companyName.trim()} · Reminder Active',
      body: '3x daily follow-up notifications and auto-clear are ready.',
      notificationDetails: details,
      payload: 'dashboard',
    );
  }
}
