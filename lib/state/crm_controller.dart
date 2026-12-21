import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/local/app_database.dart';
import '../data/repositories/crm_repository.dart';
import '../data/sync/sync_engine.dart';
import '../domain/models/crm_models.dart';
import '../domain/models/deal_stage.dart';
import '../domain/services/reminder_engine.dart';
import '../domain/utils/contact_utils.dart';
import '../domain/utils/date_utils.dart';
import '../services/app_lock_service.dart';
import '../services/backup_service.dart';
import '../services/notification_service.dart';
import '../services/update_service.dart';

class UndoAction {
  const UndoAction({required this.label, required this.onUndo});
  final String label;
  final Future<void> Function() onUndo;
}

class CrmController extends ChangeNotifier {
  CrmController({
    required this.db,
    required this.repo,
    required this.appLock,
    required this.notifications,
    required this.updater,
    this._supabase,
  });

  final AppDatabase db;
  final CrmRepository repo;
  final AppLockService appLock;
  final NotificationService notifications;
  final UpdateService updater;
  final SupabaseClient? _supabase;

  static const String _localUserId = 'local-owner';
  static const String _localWorkspaceId = 'local-workspace';

  bool _initializing = true;
  bool _authenticated = false;
  bool _localMode = false;
  bool _recoveryMode = false;
  bool _locked = false;
  bool _syncing = false;
  RemoteBackendKind _backendKind = RemoteBackendKind.multiTenant;
  String _userId = '';
  String _workspaceId = '';
  String _userEmail = '';
  String _syncError = '';

  WorkspaceSnapshot? _snapshot;
  HarvaSupabaseSyncGateway? _harvaGateway;
  RealtimeSubscriptionHandle? _realtimeSub;
  late final RealtimeDebouncer _realtimeDebouncer = RealtimeDebouncer(
    onTrigger: () => syncNow(),
  );
  bool _resyncQueued = false;
  DateTime? _lastSyncSuccessAt;
  final Map<String, String> _localClearedToday = {};
  UpdateCheckResult? _updateResult;
  bool _updateDismissed = false;
  DateTime? _backgroundedAt;

  /// Incremented on Ctrl+K / Ctrl+F so the active tab focuses its search field.
  final ValueNotifier<int> searchFocusTick = ValueNotifier<int>(0);

  /// Non-null when desktop toast notifications fall back to an in-app banner.
  final ValueNotifier<({String title, String body})?> desktopBanner =
      ValueNotifier<({String title, String body})?>(null);

  StreamSubscription<AuthState>? _authSub;
  int _selectedTabIndex = 0;

  bool get initializing => _initializing;
  bool get authenticated => _authenticated;
  bool get localMode => _localMode;
  bool get recoveryMode => _recoveryMode;
  bool get locked => _locked;
  bool get syncing => _syncing;
  RemoteBackendKind get backendKind => _backendKind;
  String get userId => _userId;
  String get workspaceId => _workspaceId;
  String get userEmail => _userEmail;
  String get syncError => _syncError;
  WorkspaceSnapshot? get snapshot => _snapshot;
  int get selectedTabIndex => _selectedTabIndex;
  UpdateCheckResult? get updateResult => _updateResult;
  bool get updateDismissed => _updateDismissed;
  bool get canSyncRemote => !_localMode && _supabase != null;

  WorkspaceProfile get profile =>
      _snapshot?.profile ??
      WorkspaceProfile(id: _workspaceId, updatedAt: DateTime.now());

  AppPreferences get preferences =>
      _snapshot?.preferences ??
      AppPreferences(
        userId: _userId,
        workspaceId: _workspaceId,
        updatedAt: DateTime.now(),
      );

  ThemeMode get themeMode {
    switch (preferences.themeMode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  List<ClientModel> get activeClients =>
      (_snapshot?.clients ?? const []).where((c) => !c.isDeleted).toList();

  Map<String, ClientModel> get clientsById => {
    for (final c in _snapshot?.clients ?? const <ClientModel>[]) c.id: c,
  };

  List<DealModel> get activeDeals {
    final deletedClients = {
      for (final c in _snapshot?.clients ?? const <ClientModel>[])
        if (c.isDeleted) c.id,
    };
    return (_snapshot?.deals ?? const [])
        .where((d) => !d.isDeleted && !deletedClients.contains(d.clientId))
        .toList();
  }

  ReminderDigest get reminderDigest => ReminderEngine.computeDigest(
    deals: activeDeals,
    clientsById: clientsById,
    activities: _snapshot?.activities ?? const [],
    now: DateTime.now(),
    localCleared: _localClearedToday,
  );

  int get trashCount {
    final cCount = (_snapshot?.clients ?? const [])
        .where((c) => c.isDeleted)
        .length;
    final dCount = (_snapshot?.deals ?? const [])
        .where((d) => d.isDeleted)
        .length;
    return cCount + dCount;
  }

  void setTab(int index) {
    _selectedTabIndex = index;
    notifyListeners();
  }

  Future<void> initialize() async {
    _initializing = true;
    notifyListeners();

    if (_supabase != null) {
      _authSub = _supabase.auth.onAuthStateChange.listen((data) {
        if (data.event == AuthChangeEvent.passwordRecovery) {
          _recoveryMode = true;
          notifyListeners();
        } else if (data.event == AuthChangeEvent.signedOut) {
          unawaited(_stopRealtime());
          _authenticated = false;
          _recoveryMode = false;
          _snapshot = null;
          notifyListeners();
        }
      });

      final session = _supabase.auth.currentSession;
      if (session != null && !session.user.isAnonymous) {
        try {
          await _openSupabaseSession(session.user);
        } catch (e) {
          final offlineRestored = await _tryRestoreOfflineSupabaseSession(
            session.user,
          );
          if (!offlineRestored) {
            _syncError = ContactUtils.friendlyError(e);
          } else {
            _syncError = 'Working offline cleanly. Tap Sync when online.';
          }
        }
      }
    } else {
      // Check if user already started local offline workspace previously.
      final existingLocal = await (db.select(
        db.workspaces,
      )..where((t) => t.id.equals(_localWorkspaceId))).getSingleOrNull();
      if (existingLocal != null) {
        await enterLocalWorkspace();
      }
    }

    _initializing = false;
    notifyListeners();
    unawaited(checkUpdatesSilently());
  }

  @override
  void dispose() {
    unawaited(_authSub?.cancel());
    unawaited(_stopRealtime());
    _realtimeDebouncer.dispose();
    searchFocusTick.dispose();
    desktopBanner.dispose();
    super.dispose();
  }

  void requestSearchFocus() {
    if (_selectedTabIndex != 0 && _selectedTabIndex != 1) {
      _selectedTabIndex = 0;
      notifyListeners();
    }
    searchFocusTick.value++;
  }

  void dismissDesktopBanner() {
    desktopBanner.value = null;
  }

  Future<void> _startRealtime() async {
    final client = _supabase;
    if (client == null || _localMode || _workspaceId.isEmpty) return;
    await _stopRealtime();
    try {
      _realtimeSub = SupabaseRealtimeBridge.subscribe(
        client: client,
        workspaceId: _workspaceId,
        backendKind: _backendKind,
        onChange: (_) => _realtimeDebouncer.schedule(),
      );
    } catch (_) {
      // Realtime is an enhancement; offline/manual sync remains resilient.
    }
  }

  Future<void> _stopRealtime() async {
    _realtimeDebouncer.cancel();
    final sub = _realtimeSub;
    _realtimeSub = null;
    if (sub != null) {
      try {
        await sub.dispose();
      } catch (_) {}
    }
  }

  void handleWindowFocusRegained() {
    if (!_authenticated || !canSyncRemote) return;
    final last = _lastSyncSuccessAt;
    if (last != null &&
        DateTime.now().difference(last) < const Duration(seconds: 4)) {
      return;
    }
    if (_realtimeSub == null) {
      unawaited(_startRealtime());
    }
    unawaited(syncNow());
  }

  void handleLifecycleState(AppLifecycleState state) async {
    if (!_authenticated) return;
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _backgroundedAt ??= DateTime.now();
      return;
    }
    if (state == AppLifecycleState.resumed) {
      final cfg = await appLock.getConfig(_userId);
      if (cfg != null && _backgroundedAt != null) {
        final elapsed = DateTime.now().difference(_backgroundedAt!).inMinutes;
        if (cfg.timeoutMinutes == 0 || elapsed >= cfg.timeoutMinutes) {
          _locked = true;
          notifyListeners();
        }
      }
      _backgroundedAt = null;
      if (canSyncRemote) {
        if (_realtimeSub == null) {
          unawaited(_startRealtime());
        }
        unawaited(syncNow());
      }
    }
  }

  Future<void> unlockWithPin(String pin) async {
    await appLock.verifyPin(_userId, pin);
    _locked = false;
    notifyListeners();
  }

  Future<bool> unlockWithBiometric() async {
    final ok = await appLock.authenticateWithBiometrics();
    if (ok) {
      _locked = false;
      notifyListeners();
    }
    return ok;
  }

  Future<void> forgotPinResetAndSignOut() async {
    await appLock.disable(_userId);
    await signOut();
  }

  Future<void> enterLocalWorkspace() async {
    _localMode = true;
    _authenticated = true;
    _userId = _localUserId;
    _workspaceId = _localWorkspaceId;
    _userEmail = 'Local Offline Workspace';
    _locked = await appLock.getConfig(_userId) != null;
    await _reloadSnapshot();
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    final client = _supabase;
    if (client == null) {
      throw const FormatException(
        'Cloud sync is not configured. Use Local Offline Workspace.',
      );
    }
    final res = await client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    final user = res.user;
    if (user == null) {
      throw const FormatException('Could not sign in. Please try again.');
    }
    await _openSupabaseSession(user);
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String companyName,
  }) async {
    final client = _supabase;
    if (client == null) {
      throw const FormatException(
        'Cloud sync is not configured. Use Local Offline Workspace.',
      );
    }
    final res = await client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {
        'company_name': companyName.trim().isEmpty
            ? 'CRM TOOL'
            : companyName.trim(),
      },
    );
    final session = res.session;
    final user = res.user;
    if (session != null && user != null) {
      await _openSupabaseSession(user, initialCompanyName: companyName);
      return true;
    }
    return false; // Email confirmation required.
  }

  Future<void> sendPasswordReset(String email) async {
    final client = _supabase;
    if (client == null) {
      throw const FormatException('Cloud sync is not configured.');
    }
    await client.auth.resetPasswordForEmail(email.trim());
  }

  Future<void> updatePassword(String newPassword) async {
    final client = _supabase;
    if (client == null) return;
    if (newPassword.length < 8) {
      throw const FormatException(
        'Choose a password with at least 8 characters.',
      );
    }
    await client.auth.updateUser(UserAttributes(password: newPassword));
    _recoveryMode = false;
    notifyListeners();
  }

  Future<bool> _tryRestoreOfflineSupabaseSession(User user) async {
    final prefRow = await (db.select(
      db.userPreferences,
    )..where((t) => t.userId.equals(user.id))).getSingleOrNull();
    if (prefRow == null) return false;
    _localMode = false;
    _userId = user.id;
    _userEmail = user.email ?? 'Partner';
    _workspaceId = prefRow.workspaceId;
    _backendKind =
        prefRow.workspaceId == HarvaSchemaAdapter.harvaSharedWorkspaceId
        ? RemoteBackendKind.harvaShared
        : RemoteBackendKind.multiTenant;
    _authenticated = true;
    _locked = await appLock.getConfig(_userId) != null;
    await _reloadSnapshot();
    return true;
  }

  Future<void> _openSupabaseSession(
    User user, {
    String? initialCompanyName,
  }) async {
    final client = _supabase!;
    _localMode = false;
    _userId = user.id;
    _userEmail = user.email ?? 'Partner';

    String wsId;
    try {
      await _ensureValidSupabaseSession();
      wsId =
          await client.rpc(
                'bootstrap_workspace',
                params: {
                  'p_company_name':
                      initialCompanyName?.trim().isNotEmpty == true
                      ? initialCompanyName!.trim()
                      : 'CRM TOOL',
                },
              )
              as String;
      _backendKind = RemoteBackendKind.multiTenant;
      _harvaGateway = null;
    } on PostgrestException catch (e) {
      final code = (e.code ?? '').trim();
      final missingFn =
          (code == 'PGRST202' ||
              code == '42883' ||
              e.message.toLowerCase().contains('bootstrap_workspace')) &&
          code != '401' &&
          code != 'PGRST301' &&
          code != 'PGRST302';
      if (!missingFn) rethrow;
      wsId = HarvaSchemaAdapter.harvaSharedWorkspaceId;
      _backendKind = RemoteBackendKind.harvaShared;
      _harvaGateway ??= HarvaSupabaseSyncGateway(client);
    }

    _workspaceId = wsId;
    _authenticated = true;
    _locked = await appLock.getConfig(_userId) != null;

    await _reloadSnapshot();
    await syncNow();
    unawaited(_startRealtime());
    notifyListeners();
  }

  Future<void> _ensureValidSupabaseSession() async {
    final client = _supabase;
    if (client == null) return;
    final session = client.auth.currentSession;
    if (session == null || session.user.isAnonymous) {
      throw const AuthException(
        'Session expired or invalid. Please sign in again.',
        statusCode: '401',
        code: 'session_not_found',
      );
    }
    if (session.isExpired) {
      final refreshed = await client.auth.refreshSession();
      final next = refreshed.session;
      if (next == null || next.isExpired) {
        throw const AuthException(
          'Session expired or invalid. Please sign in again.',
          statusCode: '401',
          code: 'session_expired',
        );
      }
    }
  }

  Future<void> signOut() async {
    await _stopRealtime();
    await notifications.clearAll();
    if (_supabase != null && !_localMode) {
      await _supabase.auth.signOut(scope: SignOutScope.local);
    }
    _authenticated = false;
    _localMode = false;
    _locked = false;
    _snapshot = null;
    _harvaGateway = null;
    _lastSyncSuccessAt = null;
    _localClearedToday.clear();
    notifyListeners();
  }

  Future<void> deleteAccountAndWipe() async {
    await _stopRealtime();
    await notifications.clearAll();
    if (_supabase != null && !_localMode) {
      if (_backendKind != RemoteBackendKind.harvaShared) {
        await _supabase.rpc('delete_my_account');
      }
      await _supabase.auth.signOut(scope: SignOutScope.local);
    }
    await appLock.disable(_userId);
    await db.clearAllData();
    _authenticated = false;
    _localMode = false;
    _locked = false;
    _snapshot = null;
    _lastSyncSuccessAt = null;
    notifyListeners();
  }

  Future<void> _reloadSnapshot() async {
    if (_workspaceId.isEmpty || _userId.isEmpty) return;
    _snapshot = await repo.loadWorkspace(
      workspaceId: _workspaceId,
      userId: _userId,
    );
    await _reconcileNotifications();
  }

  Future<void> _reconcileNotifications() async {
    try {
      await notifications.reconcile(
        deals: activeDeals,
        clientsById: clientsById,
        activities: _snapshot?.activities ?? const [],
        schedule: preferences.schedule,
        companyName: profile.displayName,
        localCleared: _localClearedToday,
      );
    } catch (_) {
      // Never block UI state mutations if OS notification channels aren't ready in tests.
    }
  }

  Future<void> syncNow() async {
    if (!canSyncRemote) return;
    if (_syncing) {
      _resyncQueued = true;
      return;
    }
    _syncing = true;
    _syncError = '';
    notifyListeners();

    try {
      await _ensureValidSupabaseSession();
      final gateway = _backendKind == RemoteBackendKind.harvaShared
          ? (_harvaGateway ??= HarvaSupabaseSyncGateway(_supabase!))
          : SupabaseSyncGateway(_supabase!);
      final engine = SyncEngine(db: db, gateway: gateway);
      final result = await engine.syncNow(
        workspaceId: _workspaceId,
        userId: _userId,
      );
      if (result.rawError != null) {
        _syncError = ContactUtils.friendlyError(result.rawError!);
      } else if (result.error != null) {
        _syncError = result.error!;
      } else {
        _lastSyncSuccessAt = DateTime.now();
      }
      await _reloadSnapshot();
    } catch (e) {
      _syncError = ContactUtils.friendlyError(e);
    } finally {
      _syncing = false;
      notifyListeners();
      if (_resyncQueued) {
        _resyncQueued = false;
        if (canSyncRemote && _syncError.isEmpty) {
          unawaited(syncNow());
        }
      }
    }
  }

  Future<void> completeOnboarding({
    required String companyName,
    required String phone,
    required ReminderSchedule schedule,
  }) async {
    await repo.saveWorkspaceProfile(
      profile.copyWith(
        companyName: companyName.trim().isEmpty
            ? 'CRM TOOL'
            : companyName.trim(),
        businessPhone: phone.trim(),
      ),
    );
    await repo.savePreferences(
      preferences.copyWith(onboardingCompleted: true, schedule: schedule),
    );
    await _reloadSnapshot();
    notifyListeners();
    unawaited(syncNow());
  }

  Future<void> updateWorkspaceProfile(WorkspaceProfile next) async {
    await repo.saveWorkspaceProfile(next);
    await _reloadSnapshot();
    notifyListeners();
    unawaited(syncNow());
  }

  Future<void> updatePreferences(AppPreferences next) async {
    await repo.savePreferences(next);
    await _reloadSnapshot();
    notifyListeners();
    unawaited(syncNow());
  }

  Future<DealModel> quickAddInquiry({
    ClientModel? existingClient,
    String? newClientName,
    String? newClientPhone,
    String locality = '',
    required String workTitle,
    int quotedAmountPaise = 0,
    String notes = '',
    String? followupDate,
    String? reminderTime,
  }) async {
    final deal = await repo.createQuickInquiry(
      workspaceId: _workspaceId,
      existingClient: existingClient,
      newClientName: newClientName,
      newClientPhone: newClientPhone,
      locality: locality,
      workTitle: workTitle,
      quotedAmountPaise: quotedAmountPaise,
      notes: notes,
      followupDate: followupDate,
      reminderTime: reminderTime,
    );
    _localClearedToday.remove(deal.id);
    await _reloadSnapshot();
    notifyListeners();
    unawaited(syncNow());
    return deal;
  }

  Future<ClientModel> saveClient(ClientModel client) async {
    final saved = await repo.saveClient(client);
    await _reloadSnapshot();
    notifyListeners();
    unawaited(syncNow());
    return saved;
  }

  Future<void> trashClient(ClientModel client) async {
    await repo.saveClient(
      client.copyWith(isDeleted: true, deletedAt: DateTime.now().toUtc()),
    );
    await _reloadSnapshot();
    notifyListeners();
    unawaited(syncNow());
  }

  Future<void> restoreClient(ClientModel client) async {
    await repo.saveClient(
      client.copyWith(isDeleted: false, clearDeletedAt: true),
    );
    await _reloadSnapshot();
    notifyListeners();
    unawaited(syncNow());
  }

  Future<DealModel> saveDeal(DealModel deal) async {
    final saved = await repo.saveDeal(deal);
    if (saved.stage.isClosed) {
      _localClearedToday[saved.id] = AppDateUtils.dateKey(DateTime.now());
      await notifications.cancelDealNotification(saved.id);
    }
    await _reloadSnapshot();
    notifyListeners();
    unawaited(syncNow());
    return saved;
  }

  Future<void> advanceStage({
    required DealModel deal,
    required DealStage targetStage,
    String lostReason = '',
  }) async {
    await repo.advanceDealStage(
      deal: deal,
      targetStage: targetStage,
      lostReason: lostReason,
    );
    if (targetStage.isClosed || targetStage != DealStage.newInquiry) {
      _localClearedToday[deal.id] = AppDateUtils.dateKey(DateTime.now());
      await notifications.cancelDealNotification(deal.id);
    }
    await _reloadSnapshot();
    notifyListeners();
    unawaited(syncNow());
  }

  Future<UndoAction> markFollowupDone(DealModel deal) async {
    final prevDate = deal.nextFollowupDate;
    final prevTime = deal.reminderTime;
    final today = AppDateUtils.dateKey(DateTime.now());

    _localClearedToday[deal.id] = today;
    await notifications.cancelDealNotification(deal.id);

    final updated = await repo.updateFollowup(
      deal: deal,
      nextFollowupDate: null,
      reminderTime: null,
      markDone: true,
    );
    await _reloadSnapshot();
    notifyListeners();
    unawaited(syncNow());

    return UndoAction(
      label: 'Undo',
      onUndo: () async {
        _localClearedToday.remove(deal.id);
        await repo.updateFollowup(
          deal: updated,
          nextFollowupDate: prevDate,
          reminderTime: prevTime,
          markDone: false,
        );
        await _reloadSnapshot();
        notifyListeners();
        unawaited(syncNow());
      },
    );
  }

  Future<void> rescheduleFollowup({
    required DealModel deal,
    required String nextDate,
    String? reminderTime,
  }) async {
    final today = AppDateUtils.dateKey(DateTime.now());
    if (nextDate.compareTo(today) > 0) {
      _localClearedToday[deal.id] = today;
    } else {
      _localClearedToday.remove(deal.id);
    }
    await notifications.cancelDealNotification(deal.id);
    await repo.updateFollowup(
      deal: deal,
      nextFollowupDate: nextDate,
      reminderTime: reminderTime,
      markDone: false,
    );
    await _reloadSnapshot();
    notifyListeners();
    unawaited(syncNow());
  }

  Future<void> trashDeal(DealModel deal) async {
    _localClearedToday[deal.id] = AppDateUtils.dateKey(DateTime.now());
    await notifications.cancelDealNotification(deal.id);
    await repo.saveDeal(
      deal.copyWith(isDeleted: true, deletedAt: DateTime.now().toUtc()),
    );
    await _reloadSnapshot();
    notifyListeners();
    unawaited(syncNow());
  }

  Future<void> restoreDeal(DealModel deal) async {
    await repo.saveDeal(deal.copyWith(isDeleted: false, clearDeletedAt: true));
    await _reloadSnapshot();
    notifyListeners();
    unawaited(syncNow());
  }

  Future<void> addNote(DealModel deal, String note) async {
    await repo.addActivity(
      workspaceId: _workspaceId,
      dealId: deal.id,
      activityType: 'Note',
      note: note,
    );
    await _reloadSnapshot();
    notifyListeners();
    unawaited(syncNow());
  }

  Future<DealPaymentModel> recordPayment({
    required DealModel deal,
    required int amountPaise,
    required String paymentMode,
    required String paymentDate,
    String referenceNote = '',
  }) async {
    final payment = await repo.recordPayment(
      deal: deal,
      amountPaise: amountPaise,
      paymentMode: paymentMode,
      paymentDate: paymentDate,
      referenceNote: referenceNote,
    );
    await _reloadSnapshot();
    notifyListeners();
    unawaited(syncNow());
    return payment;
  }

  Future<int> importJsonSnapshot(String rawJson) async {
    final count = await BackupService.restoreJsonSnapshot(
      rawJson: rawJson,
      db: db,
      workspaceId: _workspaceId,
    );
    await _reloadSnapshot();
    notifyListeners();
    return count;
  }

  String exportJsonSnapshotString() {
    final snap = _snapshot;
    if (snap == null) return '{}';
    return const JsonEncoder.withIndent(
      '  ',
    ).convert(BackupService.buildJsonSnapshot(snap));
  }

  Future<void> checkUpdatesSilently() async {
    try {
      final result = await updater.checkForUpdates();
      _updateResult = result;
      notifyListeners();
    } catch (_) {
      // Silent startup check should never interrupt offline users.
    }
  }

  Future<UpdateCheckResult> checkUpdatesManual() async {
    final result = await updater.checkForUpdates();
    _updateResult = result;
    _updateDismissed = false;
    notifyListeners();
    return result;
  }

  void dismissUpdateBanner() {
    _updateDismissed = true;
    notifyListeners();
  }
}
