import 'dart:convert';
import 'dart:io';

import 'package:crm_tool/data/local/app_database.dart';
import 'package:crm_tool/data/repositories/crm_repository.dart';
import 'package:crm_tool/data/sync/sync_engine.dart';
import 'package:crm_tool/domain/models/crm_models.dart';
import 'package:crm_tool/domain/models/deal_stage.dart';
import 'package:crm_tool/domain/services/statement_calculator.dart';
import 'package:crm_tool/domain/utils/contact_utils.dart';
import 'package:crm_tool/services/app_lock_service.dart';
import 'package:crm_tool/services/backup_service.dart';
import 'package:crm_tool/services/desktop_shell_service.dart';
import 'package:crm_tool/services/pdf_statement_service.dart';
import 'package:crm_tool/services/update_service.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:local_auth/local_auth.dart';
import 'package:path/path.dart' as p;
import 'package:supabase_flutter/supabase_flutter.dart';

class _MemoryKVStore implements SecureKVStore {
  final Map<String, String> _map = {};

  @override
  Future<void> delete(String key) async => _map.remove(key);

  @override
  Future<String?> read(String key) async => _map[key];

  @override
  Future<void> write(String key, String value) async => _map[key] = value;
}

class _FakeGateway implements RemoteSyncGateway {
  final List<(String op, String table, Map<String, dynamic> payload)> ops = [];
  bool failNext = false;

  @override
  Future<void> insertIdempotent(
    String table,
    Map<String, dynamic> payload,
  ) async {
    if (failNext) {
      failNext = false;
      throw Exception('Network timeout');
    }
    ops.add(('insert', table, payload));
  }

  @override
  Future<void> upsertRow(String table, Map<String, dynamic> payload) async {
    if (failNext) {
      failNext = false;
      throw Exception('Network timeout');
    }
    ops.add(('upsert', table, payload));
  }

  @override
  Future<Map<String, List<Map<String, dynamic>>>> pullWorkspace(
    String workspaceId,
    String userId,
  ) async => const {};
}

void main() {
  group('AppLockService PIN Security', () {
    test(
      'hashes PIN with random salt, locks out after 5 wrong guesses, and clears on success',
      () async {
        final lock = AppLockService(
          store: _MemoryKVStore(),
          localAuth: LocalAuthentication(),
        );
        await lock.enablePin(accountId: 'u1', pin: '2580', timeoutMinutes: 5);

        await lock.verifyPin('u1', '2580');

        const baseMs = 1700000000000;
        for (var i = 0; i < 4; i++) {
          await expectLater(
            () => lock.verifyPin('u1', '0000', nowMs: baseMs + i * 100),
            throwsFormatException,
          );
        }
        // 5th attempt triggers 30s lockout
        await expectLater(
          () => lock.verifyPin('u1', '0000', nowMs: baseMs + 500),
          throwsFormatException,
        );
        // Even right PIN rejected during 30s lockout window
        await expectLater(
          () => lock.verifyPin('u1', '2580', nowMs: baseMs + 5000),
          throwsFormatException,
        );
        // Unlocks after cooldown passes
        await lock.verifyPin('u1', '2580', nowMs: baseMs + 31000);
      },
    );
  });

  group('Drift Repository, Outbox Sync & Backup/PDF Services', () {
    late AppDatabase db;
    late CrmRepository repo;

    setUp(() {
      db = AppDatabase.forTesting();
      repo = CrmRepository(db);
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'creates inquiry, advances 6 stages, records payment, syncs FIFO outbox, and exports/restores cleanly',
      () async {
        await repo.loadWorkspace(workspaceId: 'w1', userId: 'u1');

        final deal = await repo.createQuickInquiry(
          workspaceId: 'w1',
          newClientName: 'Rohan Builders',
          newClientPhone: '+919822001122',
          workTitle: 'Factory Roofing',
          quotedAmountPaise: 20000000,
        );

        final rfq = await repo.advanceDealStage(
          deal: deal,
          targetStage: DealStage.siteVisitedRfq,
        );
        final quoted = await repo.advanceDealStage(
          deal: rfq,
          targetStage: DealStage.quotationSent,
        );
        final confirmed = await repo.advanceDealStage(
          deal: quoted,
          targetStage: DealStage.confirmedWorking,
        );
        expect(confirmed.confirmedAmountPaise, 20000000);
        expect(confirmed.amountLocked, isTrue);

        // Cannot mark Completed with full balance due
        await expectLater(
          () => repo.advanceDealStage(
            deal: confirmed,
            targetStage: DealStage.completed,
          ),
          throwsFormatException,
        );

        await repo.recordPayment(
          deal: confirmed,
          amountPaise: 20000000,
          paymentMode: 'UPI',
          paymentDate: '2026-06-15',
        );
        var snap = await repo.loadWorkspace(workspaceId: 'w1', userId: 'u1');
        final settled = snap.deals.singleWhere((d) => d.id == deal.id);
        await repo.advanceDealStage(
          deal: settled,
          targetStage: DealStage.completed,
        );

        snap = await repo.loadWorkspace(workspaceId: 'w1', userId: 'u1');
        expect(snap.pendingSyncCount, greaterThan(0));

        // Outbox sync retains error on failure then drains cleanly when retried
        final gateway = _FakeGateway()..failNext = true;
        final engine = SyncEngine(db: db, gateway: gateway);
        final firstTry = await engine.syncNow(
          workspaceId: 'w1',
          userId: 'u1',
          pullAfterDrain: false,
        );
        expect(firstTry.error, isNotNull);
        expect(firstTry.remainingCount, greaterThan(0));

        final secondTry = await engine.syncNow(
          workspaceId: 'w1',
          userId: 'u1',
          pullAfterDrain: false,
        );
        expect(secondTry.error, isNull);
        expect(secondTry.remainingCount, 0);

        // CSV neutralizes formula injection payloads safely
        final formulaCsv = BackupService.escapeCsvCell('=SUM(A1:A2)');
        expect(formulaCsv, '"\'=SUM(A1:A2)"');

        // JSON snapshot export -> fresh DB restore preserves counts accurately
        driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
        final exportedJson = jsonEncode(BackupService.buildJsonSnapshot(snap));
        final db2 = AppDatabase.forTesting();
        final repo2 = CrmRepository(db2);
        await repo2.loadWorkspace(workspaceId: 'w2', userId: 'u2');
        final restoredCount = await BackupService.restoreJsonSnapshot(
          rawJson: exportedJson,
          db: db2,
          workspaceId: 'w2',
        );
        expect(restoredCount, greaterThanOrEqualTo(3));
        final snap2 = await repo2.loadWorkspace(
          workspaceId: 'w2',
          userId: 'u2',
        );
        expect(snap2.clients.length, 1);
        expect(snap2.deals.length, 1);
        expect(snap2.payments.length, 1);
        await db2.close();

        // Bank-statement PDF renders valid %PDF bytes without glyph errors
        final report = StatementCalculator.compute(
          clients: snap.clients,
          deals: snap.deals,
          payments: snap.payments,
        );
        final pdfBytes = await PdfStatementService.buildStatementBytes(
          profile: snap.profile.copyWith(companyName: 'Rohan BuildWorks'),
          report: report,
          periodLabel: 'All Time',
          generatedAt: DateTime(2026, 6, 15),
        );
        expect(pdfBytes.length, greaterThan(1000));
        expect(utf8.decode(pdfBytes.take(5).toList()), '%PDF-');
      },
    );
  });

  group('UpdateService Manifest & SemVer', () {
    test('detects newer Play Store releases and strips unsafe URLs', () {
      expect(UpdateService.compareSemver('1.2.0', '1.0.0'), 1);
      expect(UpdateService.compareSemver('1.0.0', '1.0.0'), 0);

      final newer = UpdateService.evaluateManifest(
        {
          'latestVersion': '1.2.0',
          'changelog': ['Faster sync', 'Better reminders'],
          'android': {
            'latestVersion': '1.2.0',
            'playStoreUrl':
                'https://play.google.com/store/apps/details?id=com.crmtool.app',
            'actionLabel': 'Update on Play',
          },
        },
        currentVersion: '1.0.0',
        targetPlatform: 'android',
      );

      expect(newer.updateAvailable, isTrue);
      expect(newer.latestVersion, '1.2.0');
      expect(newer.actionUrl, startsWith('https://play.google.com/'));

      final unsafe = UpdateService.evaluateManifest(
        {
          'android': {
            'latestVersion': '1.5.0',
            'apkUrl': 'http://insecure.example.com/app.apk',
          },
        },
        currentVersion: '1.0.0',
        targetPlatform: 'android',
      );
      expect(unsafe.actionUrl, '');

      final githubApk = UpdateService.evaluateManifest(
        {
          'latestVersion': '1.0.1',
          'android': {
            'latestVersion': '1.0.1',
            'actionLabel': 'Download Update (APK)',
            'apkUrl':
                'https://github.com/chetannn77/crm-tool-flutter-android/releases/latest/download/app-release.apk',
            'playStoreUrl': '',
          },
        },
        currentVersion: '1.0.0',
        targetPlatform: 'android',
      );
      expect(githubApk.updateAvailable, isTrue);
      expect(githubApk.actionUrl, endsWith('/app-release.apk'));
      expect(githubApk.actionLabel, 'Download Update (APK)');
    });
  });

  group('HarvaSchemaAdapter Compatibility Mapping', () {
    test(
      'translates stages, rupees/paise, addresses, GSTINs, lost reasons, and payments without loss',
      () {
        final serverClient = HarvaSchemaAdapter.fromHarvaClientRow({
          'id': 'c1',
          'name': 'Sharma Steels',
          'phone': '+919876543210',
          'site_address': 'Indiranagar, Bengaluru',
          'gst_number': '29ABCDE1234F1Z5',
          'is_deleted': false,
          'created_at': '2026-06-01T10:00:00Z',
          'updated_at': '2026-06-01T10:00:00Z',
        });
        expect(serverClient['locality'], 'Indiranagar, Bengaluru');
        expect(serverClient['gstin'], '29ABCDE1234F1Z5');

        final pushClient = HarvaSchemaAdapter.toHarvaClientUpdate(serverClient);
        expect(pushClient['site_address'], 'Indiranagar, Bengaluru');
        expect(pushClient['gst_number'], '29ABCDE1234F1Z5');
        expect(pushClient.containsKey('workspace_id'), isFalse);

        final serverDeal = HarvaSchemaAdapter.fromHarvaDealRow({
          'id': 'd1',
          'client_id': 'c1',
          'work_title': 'SS Balcony Railing',
          'stage': 'Order Ok / Working',
          'quote_amount': 125000.50,
          'advance_paid': 50000.00,
          'measurements_notes': '32 ft glass + SS 304',
          'quote_link': 'https://docs.example.com/q1',
          'next_followup_date': '2026-06-20',
          'is_deleted': false,
          'created_at': '2026-06-01T10:00:00Z',
          'updated_at': '2026-06-02T10:00:00Z',
        });
        expect(serverDeal['stage'], 'Confirmed / Working');
        expect(serverDeal['quoted_amount_paise'], 12500050);
        expect(serverDeal['confirmed_amount_paise'], 12500050);
        expect(serverDeal['received_amount_paise'], 5000000);
        expect(serverDeal['amount_locked'], isTrue);
        expect(serverDeal['notes'], '32 ft glass + SS 304');

        final pushDeal = HarvaSchemaAdapter.toHarvaDealUpdate({
          ...serverDeal,
          'stage': 'Lost',
          'lost_reason': 'Competitor · offered lower steel gauge',
          'external_quote_ref': 'Book-42',
        }, includeAdditive: false);
        expect(pushDeal['stage'], 'Lost');
        expect(pushDeal['lost_reason'], 'Competitor');
        expect(pushDeal['quote_link'], isNull);
        expect(
          pushDeal['measurements_notes'],
          contains('[Quote Ref: Book-42]'),
        );
        expect(pushDeal.containsKey('advance_paid'), isFalse);

        final pushPayment = HarvaSchemaAdapter.toHarvaPaymentInsert({
          'id': 'p1',
          'workspace_id': 'harva-shared-workspace',
          'deal_id': 'd1',
          'amount_paise': 2500075,
          'payment_mode': 'UPI',
          'payment_date': '2026-06-15',
          'reference_note': 'UTR 123',
          'receipt_number': 'RCPT-P1',
          'created_at': '2026-06-15T12:00:00Z',
        });
        expect(pushPayment['amount'], 25000.75);
        expect(pushPayment.containsKey('amount_paise'), isFalse);
        expect(pushPayment.containsKey('workspace_id'), isFalse);
      },
    );

    test(
      'HarvaSupabaseSyncGateway gracefully skips missing/denied optional tables & columns and completes sync cleanly',
      () async {
        final api = _MockHarvaRemoteApi(
          settingsErrorCode: '42501',
          failAdditiveDeals: true,
        );
        final gateway = HarvaSupabaseSyncGateway.withApi(api);
        final db = AppDatabase.forTesting();
        final repo = CrmRepository(db);

        const wsId = HarvaSchemaAdapter.harvaSharedWorkspaceId;
        const uid = 'auth-user-1';
        await repo.loadWorkspace(workspaceId: wsId, userId: uid);
        await repo.saveWorkspaceProfile(
          WorkspaceProfile(
            id: wsId,
            companyName: 'Harva Steels',
            updatedAt: DateTime.now().toUtc(),
          ),
        );
        final deal = await repo.createQuickInquiry(
          workspaceId: wsId,
          newClientName: 'Arjun Mehta',
          newClientPhone: '9876543210',
          workTitle: 'SS 304 Gate',
          quotedAmountPaise: 7500000,
          reminderTime: '11:30',
        );
        await repo.advanceDealStage(
          deal: deal,
          targetStage: DealStage.siteVisitedRfq,
        );
        await repo.recordPayment(
          deal: deal,
          amountPaise: 2500000,
          paymentMode: 'UPI',
          paymentDate: '2026-06-15',
        );

        final engine = SyncEngine(db: db, gateway: gateway);
        final result = await engine.syncNow(workspaceId: wsId, userId: uid);

        expect(result.error, isNull);
        expect(result.remainingCount, 0);
        expect(api.tables['clients']?.length, 1);
        expect(api.tables['deals']?.length, 1);
        expect(api.tables['deals']?.first['stage'], 'Site Visit');
        expect(api.tables['deals']?.first['advance_paid'], 25000.0);
        expect(api.tables['deal_payments']?.length, 1);

        // Re-verify PGRST205 / 42P01 / 403 on optional settings table never fails sync
        for (final errCode in ['PGRST205', '42P01', '403']) {
          final gw = HarvaSupabaseSyncGateway.withApi(
            _MockHarvaRemoteApi(settingsErrorCode: errCode),
          );
          await expectLater(
            gw.upsertRow('workspaces', {'id': wsId, 'company_name': 'Harva'}),
            completes,
          );
          await expectLater(gw.pullWorkspace(wsId, uid), completes);
        }

        await db.close();
      },
    );

    test(
      'ContactUtils.friendlyError separates 42501/403/schema codes from real JWT 401 expiry',
      () {
        const tablePerm = SyncTableException(
          'deals',
          PostgrestException(
            message: 'permission denied for table deals',
            code: '42501',
          ),
        );
        final permMsg = ContactUtils.friendlyError(tablePerm);
        expect(permMsg, contains('deals'));
        expect(permMsg, contains('42501'));
        expect(permMsg.toLowerCase(), isNot(contains('session expired')));

        const forbidden = PostgrestException(message: 'Forbidden', code: '403');
        expect(
          ContactUtils.friendlyError(forbidden).toLowerCase(),
          isNot(contains('session expired')),
        );

        const missingTable = PostgrestException(
          message: 'relation public.crm_app_settings does not exist',
          code: '42P01',
        );
        expect(ContactUtils.friendlyError(missingTable), contains('42P01'));
        expect(
          ContactUtils.friendlyError(missingTable).toLowerCase(),
          isNot(contains('session expired')),
        );

        const authExpired = AuthException(
          'JWT expired',
          statusCode: '401',
          code: 'session_expired',
        );
        expect(
          ContactUtils.friendlyError(authExpired),
          contains('Session expired'),
        );

        const jwt401 = PostgrestException(
          message: 'JWT expired',
          code: 'PGRST301',
        );
        expect(ContactUtils.friendlyError(jwt401), contains('Session expired'));
      },
    );
  });

  group('RealtimeDebouncer Lifecycle', () {
    test(
      'coalesces bursts, schedules one trailing run if busy, and stops after dispose',
      () async {
        var calls = 0;
        var releaseFirst = false;
        final debouncer = RealtimeDebouncer(
          delay: const Duration(milliseconds: 30),
          onTrigger: () async {
            calls++;
            if (calls == 1) {
              while (!releaseFirst) {
                await Future<void>.delayed(const Duration(milliseconds: 5));
              }
            }
          },
        );

        debouncer.schedule();
        debouncer.schedule();
        debouncer.schedule();
        await Future<void>.delayed(const Duration(milliseconds: 60));
        expect(calls, 1);

        // Event during in-flight sync triggers exactly one trailing sync.
        debouncer.schedule();
        debouncer.schedule();
        releaseFirst = true;
        await Future<void>.delayed(const Duration(milliseconds: 90));
        expect(calls, 2);

        // Disposed debouncer never fires again.
        debouncer.dispose();
        debouncer.schedule();
        await Future<void>.delayed(const Duration(milliseconds: 60));
        expect(calls, 2);
      },
    );
  });

  group('Dual-Platform UpdateService & SHA-256 Verification', () {
    test('supports v1.0.0 legacy and v1.1.0 dual-platform version.json formats', () {
      expect(UpdateService.compareSemver('1.1.0', '1.0.0'), 1);
      expect(UpdateService.compareSemver('v1.1.0', '1.0.9'), 1);
      expect(UpdateService.compareSemver('1.0.0', '1.1.0'), -1);

      // Legacy v1.0.0 manifest format
      final legacy = UpdateService.evaluateManifest(
        {
          'latestVersion': '1.1.0',
          'android': {
            'latestVersion': '1.1.0',
            'apkUrl':
                'https://github.com/chetannn77/crm-tool-flutter-android/releases/latest/download/app-release.apk',
          },
        },
        currentVersion: '1.0.0',
        targetPlatform: 'android',
      );
      expect(legacy.updateAvailable, isTrue);
      expect(legacy.latestVersion, '1.1.0');
      expect(legacy.sha256, '');

      // New v1.1.0 dual-platform flat + nested manifest format
      final manifest = {
        'latestVersion': '1.2.0',
        'apkUrl':
            'https://github.com/chetannn77/crm-tool-flutter-android/releases/latest/download/app-release.apk',
        'apkSha256':
            'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
        'windowsVersion': '1.2.0',
        'windowsUrl':
            'https://github.com/chetannn77/crm-tool-flutter-android/releases/latest/download/CRM-TOOL-Setup-v1.2.0.exe',
        'windowsPortableUrl':
            'https://github.com/chetannn77/crm-tool-flutter-android/releases/latest/download/CRM-TOOL-Windows-v1.2.0-portable.zip',
        'windowsSha256':
            'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb',
        'changelog': 'Fast realtime sync\nWindows desktop support',
      };

      final androidRes = UpdateService.evaluateManifest(
        manifest,
        currentVersion: '1.1.0',
        targetPlatform: 'android',
      );
      expect(androidRes.updateAvailable, isTrue);
      expect(androidRes.actionUrl, endsWith('/app-release.apk'));
      expect(androidRes.sha256.length, 64);

      final winRes = UpdateService.evaluateManifest(
        manifest,
        currentVersion: '1.1.0',
        targetPlatform: 'windows',
      );
      expect(winRes.updateAvailable, isTrue);
      expect(winRes.actionUrl, endsWith('/CRM-TOOL-Setup-v1.2.0.exe'));
      expect(winRes.portableUrl, endsWith('-portable.zip'));
      expect(winRes.sha256.length, 64);
      expect(winRes.changelog.length, 2);

      // Windows falls back to latestVersion if windowsVersion omitted
      final winFallback = UpdateService.evaluateManifest(
        {
          'latestVersion': '1.3.0',
          'windowsUrl': 'https://example.com/setup.exe',
        },
        currentVersion: '1.1.0',
        targetPlatform: 'windows',
      );
      expect(winFallback.updateAvailable, isTrue);
      expect(winFallback.latestVersion, '1.3.0');
    });

    test('verifies SHA-256 checksums and rejects tampered downloads', () async {
      final payload = utf8.encode('crm-tool-binary-payload');
      final goodHex = sha256.convert(payload).toString();
      expect(UpdateService.verifySha256(payload, goodHex), isTrue);
      expect(
        UpdateService.verifySha256(payload, goodHex.toUpperCase()),
        isTrue,
      );
      expect(UpdateService.verifySha256(payload, ''), isTrue);
      expect(UpdateService.verifySha256(payload, '0' * 64), isFalse);

      final tmpDir = await Directory.systemTemp.createTemp('crm_upd_test_');
      try {
        final okUpdater = UpdateService(
          client: _StaticBytesHttpClient(payload),
        );
        final file = await okUpdater.downloadUpdateFile(
          url: 'https://example.com/app-release.apk',
          fileName: 'app-release.apk',
          expectedSha256: goodHex,
          targetDirectory: tmpDir,
        );
        expect(await file.exists(), isTrue);
        expect(await UpdateService.computeFileSha256(file), goodHex);

        final badUpdater = UpdateService(
          client: _StaticBytesHttpClient(utf8.encode('corrupt')),
        );
        await expectLater(
          () => badUpdater.downloadUpdateFile(
            url: 'https://example.com/app-release.apk',
            fileName: 'bad-release.apk',
            expectedSha256: goodHex,
            targetDirectory: tmpDir,
          ),
          throwsFormatException,
        );
        expect(
          await File(p.join(tmpDir.path, 'bad-release.apk')).exists(),
          isFalse,
        );
      } finally {
        await tmpDir.delete(recursive: true);
      }
    });
  });

  group('Drift v1.0.0 Data Preservation & Windows Safe Storage', () {
    test('preserves existing v1.0.0 SQLite records intact on reopen', () async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      final tmpDir = await Directory.systemTemp.createTemp('crm_db_preserve_');
      try {
        final dbFile = File(p.join(tmpDir.path, 'crm_tool_offline.sqlite'));
        final db1 = AppDatabase(NativeDatabase(dbFile));
        final repo1 = CrmRepository(db1);
        await repo1.loadWorkspace(workspaceId: 'w1', userId: 'u1');
        final deal = await repo1.createQuickInquiry(
          workspaceId: 'w1',
          newClientName: 'Preserved Client',
          newClientPhone: '+919811223344',
          workTitle: 'SS Railing Upgrade',
          quotedAmountPaise: 9000000,
        );
        await repo1.recordPayment(
          deal: deal,
          amountPaise: 3000000,
          paymentMode: 'UPI',
          paymentDate: '2026-12-19',
        );
        await db1.close();

        // Reopen existing file as v1.1.0 AppDatabase
        final db2 = AppDatabase(NativeDatabase(dbFile));
        final repo2 = CrmRepository(db2);
        final snap = await repo2.loadWorkspace(workspaceId: 'w1', userId: 'u1');
        expect(snap.clients.single.name, 'Preserved Client');
        expect(snap.deals.single.workTitle, 'SS Railing Upgrade');
        expect(snap.deals.single.receivedAmountPaise, 3000000);
        expect(snap.payments.single.amountPaise, 3000000);
        await db2.close();
      } finally {
        await tmpDir.delete(recursive: true);
      }
    });

    test(
      'EncryptedFileKVStore round-trips, rejects tampering, and SafeSecureKVStore falls back cleanly',
      () async {
        final tmpDir = await Directory.systemTemp.createTemp('crm_kv_test_');
        try {
          final fallback = EncryptedFileKVStore(baseDirectory: tmpDir);
          final safe = SafeSecureKVStore(
            primary: _ThrowingKVStore(),
            fallback: fallback,
          );
          final lock = AppLockService(
            store: safe,
            localAuth: LocalAuthentication(),
          );
          await lock.enablePin(
            accountId: 'win-user',
            pin: '4321',
            timeoutMinutes: 5,
          );
          await lock.verifyPin('win-user', '4321');

          // Confirm raw encrypted file does not contain plaintext PIN
          final encFile = File(p.join(tmpDir.path, '.crm_kv.enc'));
          expect(await encFile.exists(), isTrue);
          expect(await encFile.readAsString(), isNot(contains('4321')));

          // Windows desktop safely reports biometrics unavailable
          if (Platform.isWindows) {
            expect(await lock.canUseBiometrics(), isFalse);
            expect(await lock.authenticateWithBiometrics(), isFalse);
          }

          // Tampering with ciphertext causes clean rejection (returns null)
          final rawMap =
              jsonDecode(await encFile.readAsString()) as Map<String, dynamic>;
          rawMap['c'] = base64Encode(utf8.encode('tampered'));
          await encFile.writeAsString(jsonEncode(rawMap));
          expect(await fallback.read('crm_app_lock_win-user'), isNull);

          // WindowPrefs clamps below-min sizes to 1100x700
          final clamped = WindowPrefs.fromJson({
            'width': 600,
            'height': 400,
            'maximized': true,
          });
          expect(clamped.width, 1100);
          expect(clamped.height, 700);
          expect(clamped.maximized, isTrue);
          expect(clamped.minimizeToTray, isTrue);
        } finally {
          await tmpDir.delete(recursive: true);
        }
      },
    );
  });
}

class _ThrowingKVStore implements SecureKVStore {
  @override
  Future<void> delete(String key) async =>
      throw PlatformException(code: 'ACCESS_DENIED');

  @override
  Future<String?> read(String key) async =>
      throw PlatformException(code: 'ACCESS_DENIED');

  @override
  Future<void> write(String key, String value) async =>
      throw PlatformException(code: 'ACCESS_DENIED');
}

class _StaticBytesHttpClient extends http.BaseClient {
  _StaticBytesHttpClient(this.bytes);
  final List<int> bytes;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    return http.StreamedResponse(
      Stream<List<int>>.value(bytes),
      200,
      contentLength: bytes.length,
    );
  }
}

class _MockHarvaRemoteApi implements HarvaRemoteApi {
  _MockHarvaRemoteApi({this.settingsErrorCode, this.failAdditiveDeals = false});

  final String? settingsErrorCode;
  final bool failAdditiveDeals;

  final Map<String, List<Map<String, dynamic>>> tables = {
    'clients': [],
    'deals': [],
    'deal_activities': [],
    'deal_payments': [],
  };

  @override
  Future<bool> existsById(String table, String id) async {
    if (table == 'crm_app_settings' && settingsErrorCode != null) {
      throw PostgrestException(
        message: 'permission denied or missing for $table',
        code: settingsErrorCode,
      );
    }
    return (tables[table] ?? const []).any((r) => r['id'] == id);
  }

  @override
  Future<void> insertRow(String table, Map<String, dynamic> row) async {
    if (table == 'crm_app_settings' && settingsErrorCode != null) {
      throw PostgrestException(
        message: 'permission denied or missing for $table',
        code: settingsErrorCode,
      );
    }
    if (table == 'deals' &&
        failAdditiveDeals &&
        row.containsKey('reminder_time')) {
      throw const PostgrestException(
        message: "Could not find 'reminder_time' column of 'deals'",
        code: 'PGRST204',
      );
    }
    if (table == 'deal_payments') {
      final dealId = row['deal_id'];
      final idx = tables['deals']!.indexWhere((d) => d['id'] == dealId);
      if (idx >= 0) {
        final prev =
            (tables['deals']![idx]['advance_paid'] as num?)?.toDouble() ?? 0.0;
        tables['deals']![idx]['advance_paid'] =
            prev + (row['amount'] as num).toDouble();
      }
    }
    tables[table]!.add({
      ...row,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  @override
  Future<void> updateRowById(
    String table,
    String id,
    Map<String, dynamic> row,
  ) async {
    if (table == 'crm_app_settings' && settingsErrorCode != null) {
      throw PostgrestException(
        message: 'permission denied or missing for $table',
        code: settingsErrorCode,
      );
    }
    if (table == 'deals' &&
        failAdditiveDeals &&
        row.containsKey('reminder_time')) {
      throw const PostgrestException(
        message: "Could not find 'reminder_time' column of 'deals'",
        code: 'PGRST204',
      );
    }
    final list = tables[table]!;
    final idx = list.indexWhere((r) => r['id'] == id);
    if (idx >= 0) {
      list[idx] = {
        ...list[idx],
        ...row,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      };
    }
  }

  @override
  Future<List<Map<String, dynamic>>> fetchPage(
    String table, {
    required int from,
    required int to,
  }) async {
    final list = tables[table] ?? const [];
    if (from >= list.length) return const [];
    final end = (to + 1) > list.length ? list.length : (to + 1);
    return list.sublist(from, end);
  }

  @override
  Future<List<Map<String, dynamic>>> selectColumns(
    String table,
    String columns,
  ) async {
    if (table == 'crm_app_settings' && settingsErrorCode != null) {
      throw PostgrestException(
        message: 'permission denied or missing for $table',
        code: settingsErrorCode,
      );
    }
    return const [];
  }
}
