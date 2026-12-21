import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../core/config/app_config.dart';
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
  bool _pluginAvailable = false;
  void Function(String payload)? _onTap;
  void Function(String title, String body)? _inAppBannerCallback;

  void setInAppBannerCallback(void Function(String title, String body)? cb) {
    _inAppBannerCallback = cb;
  }

  bool get _isAndroid => !kIsWeb && Platform.isAndroid;
  bool get _isWindows => !kIsWeb && Platform.isWindows;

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

    try {
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const windowsSettings = WindowsInitializationSettings(
        appName: AppConfig.appName,
        appUserModelId: AppConfig.windowsAppUserModelId,
        guid: AppConfig.windowsNotificationGuid,
        groupName: _channelId,
      );
      const settings = InitializationSettings(
        android: androidSettings,
        windows: windowsSettings,
      );

      await _plugin.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: (response) {
          final payload = response.payload;
          if (payload != null && payload.isNotEmpty) {
            _onTap?.call(payload);
          }
        },
      );

      if (_isAndroid) {
        final androidImpl = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        await androidImpl?.createNotificationChannel(
          const AndroidNotificationChannel(
            _channelId,
            _channelName,
            description: _channelDescription,
            importance: Importance.high,
          ),
        );
      }
      _pluginAvailable = true;
    } catch (_) {
      // Headless runs or Windows sessions without toast support fall back cleanly.
      _pluginAvailable = false;
    }
    _initialized = true;
  }

  Future<bool> requestPermissions() async {
    if (_noop) return true;
    if (!_isAndroid) return true;
    await initialize(onTap: _onTap);
    if (!_pluginAvailable) return false;
    try {
      final androidImpl = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (androidImpl == null) return true;
      final granted = await androidImpl.requestNotificationsPermission();
      return granted ?? true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> areNotificationsEnabled() async {
    if (_noop || kIsWeb) return false;
    if (!_isAndroid) return _pluginAvailable;
    try {
      final androidImpl = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return (await androidImpl?.areNotificationsEnabled()) ?? true;
    } catch (_) {
      return false;
    }
  }

  NotificationDetails _buildDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.high,
        priority: Priority.high,
      ),
      windows: WindowsNotificationDetails(),
    );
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
    if (!_pluginAvailable) return;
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

    try {
      // Clear previously scheduled items and re-apply cleanly so cleared/done deals vanish immediately.
      await _plugin.cancelAll();
      final details = _buildDetails();
      for (final item in planned) {
        final tzDate = tz.TZDateTime.from(item.scheduledAt, tz.local);
        try {
          await _plugin.zonedSchedule(
            id: item.id,
            title: item.title,
            body: item.body,
            scheduledDate: tzDate,
            notificationDetails: details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            payload: item.payload,
          );
        } catch (_) {
          // On Windows, DesktopShellService periodic timer acts as a resilient backup.
          if (!_isAndroid) break;
        }
      }
    } catch (_) {
      // Never block UI state mutations if OS notification scheduler is unavailable.
    }
  }

  Future<void> showImmediateReminder({
    required int id,
    required String title,
    required String body,
    String payload = 'dashboard',
  }) async {
    if (_noop) return;
    await initialize(onTap: _onTap);
    var shown = false;
    if (_pluginAvailable) {
      try {
        await _plugin.show(
          id: id,
          title: title,
          body: body,
          notificationDetails: _buildDetails(),
          payload: payload,
        );
        shown = true;
      } catch (_) {
        shown = false;
      }
    }
    if (!shown && _isWindows) {
      _inAppBannerCallback?.call(title, body);
    }
  }

  Future<void> cancelDealNotification(String dealId) async {
    if (_noop) return;
    await initialize(onTap: _onTap);
    if (!_pluginAvailable) return;
    try {
      await _plugin.cancel(id: ReminderEngine.dealNotificationId(dealId));
    } catch (_) {}
  }

  Future<void> clearAll() async {
    if (_noop) return;
    await initialize(onTap: _onTap);
    if (!_pluginAvailable) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }

  Future<void> showTestNotification(String companyName) async {
    if (_noop) return;
    await initialize(onTap: _onTap);
    if (_isAndroid) {
      final granted = await requestPermissions();
      if (!granted) {
        throw const FormatException(
          'Allow CRM TOOL notifications in Android Settings.',
        );
      }
    }
    final title =
        '${companyName.trim().isEmpty ? 'CRM TOOL' : companyName.trim()} · Reminder Active';
    const body = '3x daily follow-up notifications and auto-clear are ready.';

    if (!_pluginAvailable) {
      if (_isWindows && _inAppBannerCallback != null) {
        _inAppBannerCallback!.call(title, body);
        return;
      }
      throw const FormatException(
        'Desktop notifications are unavailable in this Windows session.',
      );
    }
    try {
      await _plugin.show(
        id: 99,
        title: title,
        body: body,
        notificationDetails: _buildDetails(),
        payload: 'dashboard',
      );
    } catch (_) {
      if (_isWindows && _inAppBannerCallback != null) {
        _inAppBannerCallback!.call(title, body);
        return;
      }
      rethrow;
    }
  }
}
