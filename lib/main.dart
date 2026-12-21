import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_displaymode/flutter_displaymode.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'data/local/app_database.dart';
import 'data/repositories/crm_repository.dart';
import 'services/app_lock_service.dart';
import 'services/desktop_shell_service.dart';
import 'services/notification_service.dart';
import 'services/update_service.dart';
import 'state/crm_controller.dart';
import 'ui/screens/app_lock_screen.dart';
import 'ui/screens/auth_screen.dart';
import 'ui/screens/home_shell.dart';
import 'ui/screens/onboarding_screen.dart';
import 'ui/widgets/crm_widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppTheme.allowFontFetching = true;

  if (!kIsWeb && Platform.isAndroid) {
    try {
      await FlutterDisplayMode.setHighRefreshRate();
    } catch (_) {
      // Older devices fall back seamlessly to default refresh rate.
    }
  }

  if (!kIsWeb && Platform.isWindows) {
    await DesktopShellService.instance.initializeWindowBeforeRun();
  }

  SupabaseClient? supabaseClient;
  if (AppConfig.hasSupabase) {
    try {
      final initialized = await Supabase.initialize(
        url: AppConfig.supabaseUrl.trim(),
        publishableKey: AppConfig.supabaseAnonKey.trim(),
      );
      supabaseClient = initialized.client;
    } catch (_) {
      // Invalid or unreachable runtime config still lets Offline Mode work cleanly.
    }
  }

  final db = await AppDatabase.open();
  final controller = CrmController(
    db: db,
    repo: CrmRepository(db),
    appLock: AppLockService(),
    notifications: NotificationService.instance,
    updater: UpdateService(),
    supabase: supabaseClient,
  );

  NotificationService.instance.setInAppBannerCallback((title, body) {
    controller.desktopBanner.value = (title: title, body: body);
  });

  await NotificationService.instance.initialize(
    onTap: (_) {
      controller.setTab(0);
      if (!kIsWeb && Platform.isWindows) {
        DesktopShellService.instance.restoreWindow();
      }
    },
  );
  await controller.initialize();
  if (!kIsWeb && Platform.isWindows) {
    await DesktopShellService.instance.attachController(controller);
  }

  runApp(CrmToolApp(controller: controller));
}

class CrmToolApp extends StatefulWidget {
  const CrmToolApp({super.key, required this.controller});
  final CrmController controller;

  @override
  State<CrmToolApp> createState() => _CrmToolAppState();
}

class _CrmToolAppState extends State<CrmToolApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    widget.controller.handleLifecycleState(state);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        return MaterialApp(
          title: AppConfig.appName,
          debugShowCheckedModeBanner: false,
          themeMode: c.themeMode,
          theme: AppTheme.build(Brightness.light),
          darkTheme: AppTheme.build(Brightness.dark),
          home: _buildHome(c),
        );
      },
    );
  }

  Widget _buildHome(CrmController c) {
    if (c.initializing) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CrmLogoMark(size: 56),
              SizedBox(height: 16),
              CircularProgressIndicator(strokeWidth: 2.5),
            ],
          ),
        ),
      );
    }
    if (!c.authenticated) {
      return AuthScreen(controller: c);
    }
    if (c.locked) {
      return AppLockScreen(controller: c);
    }
    if (!c.preferences.onboardingCompleted) {
      return OnboardingScreen(controller: c);
    }
    return HomeShell(controller: c);
  }
}
