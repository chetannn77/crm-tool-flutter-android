import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:screen_retriever/screen_retriever.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import '../core/config/app_config.dart';
import '../domain/services/reminder_engine.dart';
import '../domain/utils/date_utils.dart';
import '../state/crm_controller.dart';
import 'notification_service.dart';

class WindowPrefs {
  const WindowPrefs({
    this.width = 1280,
    this.height = 780,
    this.x,
    this.y,
    this.maximized = false,
    this.minimizeToTray = true,
  });

  final double width;
  final double height;
  final double? x;
  final double? y;
  final bool maximized;
  final bool minimizeToTray;

  WindowPrefs copyWith({
    double? width,
    double? height,
    double? x,
    double? y,
    bool? maximized,
    bool? minimizeToTray,
  }) {
    return WindowPrefs(
      width: width ?? this.width,
      height: height ?? this.height,
      x: x ?? this.x,
      y: y ?? this.y,
      maximized: maximized ?? this.maximized,
      minimizeToTray: minimizeToTray ?? this.minimizeToTray,
    );
  }

  Map<String, dynamic> toJson() => {
    'width': width,
    'height': height,
    if (x != null) 'x': x,
    if (y != null) 'y': y,
    'maximized': maximized,
    'minimizeToTray': minimizeToTray,
  };

  static WindowPrefs fromJson(Map<String, dynamic> map) {
    final w = ((map['width'] as num?)?.toDouble() ?? 1280).clamp(
      1100.0,
      4096.0,
    );
    final h = ((map['height'] as num?)?.toDouble() ?? 780).clamp(700.0, 2560.0);
    return WindowPrefs(
      width: w,
      height: h,
      x: (map['x'] as num?)?.toDouble(),
      y: (map['y'] as num?)?.toDouble(),
      maximized: (map['maximized'] as bool?) ?? false,
      minimizeToTray: (map['minimizeToTray'] as bool?) ?? true,
    );
  }
}

/// Manages native Windows desktop behaviors: window bounds persistence,
/// min size (1100x700), system tray menu & dynamic tooltip, minimize-to-tray,
/// focus sync hook, and periodic desktop toast reminders.
class DesktopShellService with WindowListener, TrayListener {
  DesktopShellService._();
  static final DesktopShellService instance = DesktopShellService._();

  static const Size minWindowSize = Size(1100, 700);

  CrmController? _controller;
  WindowPrefs _prefs = const WindowPrefs();
  bool _initialized = false;
  bool _trayReady = false;
  bool _quitting = false;
  bool _shownTrayHint = false;
  Timer? _saveTimer;
  Timer? _reminderTimer;
  final Set<String> _firedReminderKeys = {};
  String _lastTooltip = '';
  VoidCallback? _controllerListener;

  bool get isWindows => !kIsWeb && Platform.isWindows;
  bool get minimizeToTray => _prefs.minimizeToTray;

  Future<File> _prefsFile() async {
    final dir = await getApplicationSupportDirectory();
    if (!await dir.exists()) await dir.create(recursive: true);
    return File(p.join(dir.path, 'window_state.json'));
  }

  Future<void> _loadPrefs() async {
    try {
      final f = await _prefsFile();
      if (!await f.exists()) return;
      final decoded = jsonDecode(await f.readAsString());
      if (decoded is Map<String, dynamic>) {
        _prefs = WindowPrefs.fromJson(decoded);
      }
    } catch (_) {
      _prefs = const WindowPrefs();
    }
  }

  Future<void> _persistPrefsNow() async {
    if (!isWindows) return;
    try {
      final maximized = await windowManager.isMaximized();
      if (!maximized) {
        final bounds = await windowManager.getBounds();
        if (bounds.width >= minWindowSize.width &&
            bounds.height >= minWindowSize.height) {
          _prefs = _prefs.copyWith(
            width: bounds.width,
            height: bounds.height,
            x: bounds.left,
            y: bounds.top,
            maximized: false,
          );
        }
      } else {
        _prefs = _prefs.copyWith(maximized: true);
      }
      final f = await _prefsFile();
      await f.writeAsString(jsonEncode(_prefs.toJson()), flush: true);
    } catch (_) {
      // Never break shutdown or resize if disk write fails.
    }
  }

  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 500), () {
      unawaited(_persistPrefsNow());
    });
  }

  Future<void> initializeWindowBeforeRun() async {
    if (!isWindows) return;
    try {
      await _loadPrefs();
      await windowManager.ensureInitialized();

      final options = WindowOptions(
        size: Size(_prefs.width, _prefs.height),
        minimumSize: minWindowSize,
        center: _prefs.x == null || _prefs.y == null,
        title: AppConfig.appName,
      );

      await windowManager.waitUntilReadyToShow(options, () async {
        await windowManager.setPreventClose(true);
        if (_prefs.x != null && _prefs.y != null) {
          try {
            final primary = await screenRetriever.getPrimaryDisplay();
            final visible = primary.visibleSize ?? primary.size;
            final validX = _prefs.x! >= -200 && _prefs.x! < visible.width - 100;
            final validY =
                _prefs.y! >= -100 && _prefs.y! < visible.height - 100;
            if (validX && validY) {
              await windowManager.setPosition(Offset(_prefs.x!, _prefs.y!));
            }
          } catch (_) {}
        }
        if (_prefs.maximized) {
          await windowManager.maximize();
        }
        await windowManager.show();
        await windowManager.focus();
      });
    } catch (_) {
      // Do not block startup if window_manager encounters an unexpected OS issue.
    }
  }

  Future<void> attachController(CrmController controller) async {
    if (!isWindows || _initialized) return;
    _controller = controller;
    _initialized = true;

    windowManager.addListener(this);
    trayManager.addListener(this);

    try {
      await trayManager.setIcon('assets/app_icon.ico');
      _trayReady = true;
      await _rebuildTrayMenu();
      _updateTrayTooltip();
    } catch (_) {
      _trayReady = false;
    }

    _controllerListener = () {
      _updateTrayTooltip();
    };
    controller.addListener(_controllerListener!);

    _reminderTimer = Timer.periodic(
      const Duration(seconds: 60),
      (_) => unawaited(_checkDesktopReminders()),
    );
  }

  Future<void> setMinimizeToTray(bool enabled) async {
    _prefs = _prefs.copyWith(minimizeToTray: enabled);
    try {
      final f = await _prefsFile();
      await f.writeAsString(jsonEncode(_prefs.toJson()), flush: true);
    } catch (_) {}
    await _rebuildTrayMenu();
  }

  Future<void> _rebuildTrayMenu() async {
    if (!_trayReady) return;
    final menu = Menu(
      items: [
        MenuItem(key: 'open', label: 'Open CRM TOOL'),
        MenuItem(key: 'sync', label: 'Sync Now'),
        MenuItem.checkbox(
          key: 'toggle_tray',
          label: 'Minimize to Tray on Close',
          checked: _prefs.minimizeToTray,
        ),
        MenuItem.separator(),
        MenuItem(key: 'quit', label: 'Quit CRM TOOL'),
      ],
    );
    await trayManager.setContextMenu(menu);
  }

  void _updateTrayTooltip() {
    if (!_trayReady || _controller == null) return;
    final digest = _controller!.reminderDigest;
    final parts = <String>[];
    if (digest.overdue > 0) parts.add('${digest.overdue} overdue');
    if (digest.dueToday > 0) parts.add('${digest.dueToday} due today');
    if (digest.pendingInquiries > 0 && parts.isEmpty) {
      parts.add('${digest.pendingInquiries} inquiries');
    }
    final tip = parts.isEmpty
        ? 'CRM TOOL · All caught up'
        : 'CRM TOOL · ${parts.join(' · ')}';
    if (tip != _lastTooltip) {
      _lastTooltip = tip;
      unawaited(trayManager.setToolTip(tip));
    }
  }

  Future<void> restoreWindow() async {
    if (!isWindows) return;
    try {
      if (await windowManager.isMinimized()) {
        await windowManager.restore();
      }
      await windowManager.show();
      await windowManager.focus();
    } catch (_) {}
  }

  Future<void> quitCleanly() async {
    if (_quitting) return;
    _quitting = true;
    _saveTimer?.cancel();
    _reminderTimer?.cancel();
    if (_controller != null && _controllerListener != null) {
      _controller!.removeListener(_controllerListener!);
    }
    await _persistPrefsNow();
    try {
      if (_trayReady) await trayManager.destroy();
    } catch (_) {}
    try {
      await _controller?.db.close();
    } catch (_) {}
    try {
      windowManager.removeListener(this);
      trayManager.removeListener(this);
      await windowManager.setPreventClose(false);
      await windowManager.destroy();
    } catch (_) {
      exit(0);
    }
    exit(0);
  }

  Future<void> _checkDesktopReminders() async {
    final c = _controller;
    if (c == null || !c.authenticated || c.locked) return;
    final sched = c.preferences.schedule;
    if (!sched.enabled) return;

    final now = DateTime.now();
    final today = AppDateUtils.dateKey(now);
    final hhmm =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    // Prune stale day keys at midnight rollover.
    _firedReminderKeys.removeWhere((k) => !k.contains(today));

    final digest = ReminderEngine.computeDigest(
      deals: c.activeDeals,
      clientsById: c.clientsById,
      activities: c.snapshot?.activities ?? const [],
      now: now,
    );

    // 1. Exact-time deal reminders matching current minute.
    for (final deal in c.activeDeals) {
      if (deal.stage.isClosed) continue;
      if (deal.nextFollowupDate != today || deal.reminderTime != hhmm) continue;
      final key = 'deal:${deal.id}:$today:$hhmm';
      if (_firedReminderKeys.add(key)) {
        final client = c.clientsById[deal.clientId];
        await NotificationService.instance.showImmediateReminder(
          id: ReminderEngine.dealNotificationId(deal.id),
          title: '${c.profile.displayName} · Follow-Up Due',
          body: '${deal.workTitle}${client != null ? ' — ${client.name}' : ''}',
          payload: deal.id,
        );
      }
    }

    // 2. Scheduled 3x daily digest slots.
    final slots = <(String, bool, String, String)>[
      ('morning', sched.morningEnabled, sched.morningTime, 'Morning Digest'),
      (
        'afternoon',
        sched.afternoonEnabled,
        sched.afternoonTime,
        'Afternoon Digest',
      ),
      ('evening', sched.eveningEnabled, sched.eveningTime, 'Evening Wrap-Up'),
    ];
    for (final slot in slots) {
      if (!slot.$2 || slot.$3 != hhmm) continue;
      if (digest.urgentItems.isEmpty) continue;
      final key = 'slot:$today:${slot.$1}';
      if (_firedReminderKeys.add(key)) {
        await NotificationService.instance.showImmediateReminder(
          id: 900 + slots.indexOf(slot),
          title: '${c.profile.displayName} · ${slot.$4}',
          body:
              '${digest.urgentItems.length} follow-up(s) due (${digest.overdue} overdue, ${digest.dueToday} today).',
          payload: 'dashboard',
        );
      }
    }
  }

  Future<void> openDataFolder() async {
    if (!isWindows) return;
    final dir = await getApplicationSupportDirectory();
    if (!await dir.exists()) await dir.create(recursive: true);
    await Process.run('explorer.exe', [dir.path]);
  }

  @override
  void onWindowClose() async {
    if (_quitting) return;
    if (_prefs.minimizeToTray && _trayReady) {
      await _persistPrefsNow();
      await windowManager.hide();
      if (!_shownTrayHint) {
        _shownTrayHint = true;
        unawaited(
          NotificationService.instance.showImmediateReminder(
            id: 999,
            title: 'CRM TOOL is running in the tray',
            body:
                'Follow-up reminders & live sync stay active. Right-click the tray icon to Quit.',
          ),
        );
      }
    } else {
      await quitCleanly();
    }
  }

  @override
  void onWindowFocus() {
    _controller?.handleWindowFocusRegained();
  }

  @override
  void onWindowResize() => _scheduleSave();

  @override
  void onWindowMove() => _scheduleSave();

  @override
  void onWindowMaximize() => _scheduleSave();

  @override
  void onWindowUnmaximize() => _scheduleSave();

  @override
  void onTrayIconMouseDown() {
    unawaited(restoreWindow());
  }

  @override
  void onTrayIconRightMouseDown() {
    unawaited(trayManager.popUpContextMenu());
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    switch (menuItem.key) {
      case 'open':
        unawaited(restoreWindow());
      case 'sync':
        unawaited(_controller?.syncNow() ?? Future.value());
      case 'toggle_tray':
        unawaited(setMinimizeToTray(!_prefs.minimizeToTray));
      case 'quit':
        unawaited(quitCleanly());
    }
  }
}
