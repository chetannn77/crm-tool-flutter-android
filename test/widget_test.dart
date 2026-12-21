import 'package:crm_tool/core/config/app_config.dart';
import 'package:crm_tool/data/local/app_database.dart';
import 'package:crm_tool/data/repositories/crm_repository.dart';
import 'package:crm_tool/main.dart';
import 'package:crm_tool/services/app_lock_service.dart';
import 'package:crm_tool/services/notification_service.dart';
import 'package:crm_tool/services/update_service.dart';
import 'package:crm_tool/state/crm_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:local_auth/local_auth.dart';

class _MemStore implements SecureKVStore {
  final Map<String, String> _m = {};
  @override
  Future<void> delete(String key) async => _m.remove(key);
  @override
  Future<String?> read(String key) async => _m[key];
  @override
  Future<void> write(String key, String value) async => _m[key] = value;
}

class _NoopHttpClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async =>
      http.StreamedResponse(const Stream.empty(), 200);
}

class _StubUpdateService extends UpdateService {
  _StubUpdateService() : super(client: _NoopHttpClient());

  @override
  Future<UpdateCheckResult> checkForUpdates({String? targetPlatform}) async {
    return const UpdateCheckResult(
      updateAvailable: false,
      currentVersion: AppConfig.appVersion,
      latestVersion: AppConfig.appVersion,
      changelog: [],
      actionLabel: '',
      actionUrl: '',
    );
  }
}

void main() {
  testWidgets(
    '360px flow: Offline -> 2-step Onboarding -> Quick Inquiry -> Done auto-clear -> 5 tabs',
    (tester) async {
      tester.view.physicalSize = const Size(360 * 2, 760 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = AppDatabase.forTesting();
      final controller = CrmController(
        db: db,
        repo: CrmRepository(db),
        appLock: AppLockService(
          store: _MemStore(),
          localAuth: LocalAuthentication(),
        ),
        notifications: NotificationService(noop: true),
        updater: _StubUpdateService(),
      );
      await tester.runAsync(() => controller.initialize());

      await tester.pumpWidget(CrmToolApp(controller: controller));
      await tester.pumpAndSettle();

      expect(find.text('CRM TOOL'), findsWidgets);
      await tester.ensureVisible(find.text('Use Local Offline Workspace'));
      await tester.tap(find.text('Use Local Offline Workspace'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
      await tester.pumpAndSettle();

      // Onboarding Step 1 -> Save Company Name -> Step 2
      await tester.enterText(find.byType(TextField).first, 'Skyline Traders');
      await tester.tap(find.text('Next: Reminder Times'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Get Started'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
      await tester.pumpAndSettle();

      // Dynamic company branding visible in top-left header
      expect(find.text('Skyline Traders'), findsWidgets);

      // Quick Inquiry 3-field add
      await tester.tap(find.text('Quick Inquiry'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, '1. Client Name'),
        'Vikram Mehta',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, '2. Mobile Number'),
        '9820112233',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, '3. Work Title'),
        'Showroom Glass Facade',
      );
      await tester.tap(find.text('Save Inquiry'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Showroom Glass Facade'), findsWidgets);

      // Mark follow-up Done from banner -> alert clears immediately & Undo appears
      await tester.tap(find.text('Done').first);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Undo'), findsOneWidget);
      expect(controller.reminderDigest.urgentItems, isEmpty);

      // Navigate all 5 tabs on 360px screen with zero layout overflow
      for (final label in [
        'Pipeline',
        'Payments',
        'Reports',
        'Settings',
        'Today',
      ]) {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }

      // Company setup in Settings automatically shows Onboarding value
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Skyline Traders'), findsWidgets);

      await tester.runAsync(() => db.close());
    },
  );

  testWidgets(
    '1280px desktop layout: collapsible sidebar, keyboard hints, and multi-column tabs',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = AppDatabase.forTesting();
      final controller = CrmController(
        db: db,
        repo: CrmRepository(db),
        appLock: AppLockService(
          store: _MemStore(),
          localAuth: LocalAuthentication(),
        ),
        notifications: NotificationService(noop: true),
        updater: _StubUpdateService(),
      );
      await tester.runAsync(() async {
        await controller.initialize();
        await controller.enterLocalWorkspace();
        await controller.completeOnboarding(
          companyName: 'Apex Desktop',
          phone: '9876543210',
          schedule: controller.preferences.schedule,
        );
        await controller.quickAddInquiry(
          newClientName: 'Kiran Rao',
          newClientPhone: '+919820001122',
          workTitle: 'Lobby Steel Cladding',
          quotedAmountPaise: 12000000,
        );
      });

      await tester.pumpWidget(CrmToolApp(controller: controller));
      await tester.pumpAndSettle();

      // Desktop sidebar renders with Quick Inquiry & Search shortcut button
      expect(find.text('Search  Ctrl+K'), findsOneWidget);
      expect(find.text('Ctrl+N New · Ctrl+K Search · F5 Sync'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      // Cycle all 5 tabs on wide desktop layout with zero overflow errors
      for (final label in [
        'Pipeline',
        'Payments',
        'Reports',
        'Settings',
        'Today',
      ]) {
        await tester.tap(find.text(label).first);
        await tester.pumpAndSettle();
      }

      // Collapse & expand sidebar
      await tester.tap(find.byTooltip('Collapse sidebar'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Expand sidebar'));
      await tester.pumpAndSettle();

      await tester.runAsync(() => db.close());
    },
  );
}
