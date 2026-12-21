import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/models/deal_stage.dart';
import '../../domain/utils/contact_utils.dart';
import '../local/app_database.dart';

enum RemoteBackendKind { multiTenant, harvaShared }

abstract class RemoteSyncGateway {
  Future<void> upsertRow(String table, Map<String, dynamic> payload);
  Future<void> insertIdempotent(String table, Map<String, dynamic> payload);
  Future<Map<String, List<Map<String, dynamic>>>> pullWorkspace(
    String workspaceId,
    String userId,
  );
}

abstract class HarvaRemoteApi {
  Future<bool> existsById(String table, String id);
  Future<void> insertRow(String table, Map<String, dynamic> row);
  Future<void> updateRowById(String table, String id, Map<String, dynamic> row);
  Future<List<Map<String, dynamic>>> fetchPage(
    String table, {
    required int from,
    required int to,
  });
  Future<List<Map<String, dynamic>>> selectColumns(
    String table,
    String columns,
  );
}

class SupabaseHarvaRemoteApi implements HarvaRemoteApi {
  SupabaseHarvaRemoteApi(this.client);

  final SupabaseClient client;

  @override
  Future<bool> existsById(String table, String id) async {
    final existing = await client
        .from(table)
        .select('id')
        .eq('id', id)
        .maybeSingle();
    return existing != null;
  }

  @override
  Future<void> insertRow(String table, Map<String, dynamic> row) async {
    await client.from(table).insert(row);
  }

  @override
  Future<void> updateRowById(
    String table,
    String id,
    Map<String, dynamic> row,
  ) async {
    await client.from(table).update(row).eq('id', id);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchPage(
    String table, {
    required int from,
    required int to,
  }) async {
    final rows =
        await client.from(table).select('*').order('id').range(from, to)
            as List;
    return List<Map<String, dynamic>>.from(rows);
  }

  @override
  Future<List<Map<String, dynamic>>> selectColumns(
    String table,
    String columns,
  ) async {
    final rows = await client.from(table).select(columns) as List;
    return List<Map<String, dynamic>>.from(rows);
  }
}

class HarvaSchemaAdapter {
  HarvaSchemaAdapter._();

  static const String harvaSharedWorkspaceId = 'harva-shared-workspace';
  static const List<String> allowedLostReasons = [
    'Price High',
    'Competitor',
    'Project Delayed',
    'Out of Area',
    'Other',
  ];

  static int rupeesToPaise(Object? value) {
    if (value == null) return 0;
    if (value is int) return value * 100;
    if (value is num) return (value.toDouble() * 100).round();
    final parsed = double.tryParse(value.toString().trim());
    if (parsed == null || !parsed.isFinite) return 0;
    return (parsed * 100).round();
  }

  static double paiseToRupees(int paise) {
    return double.parse((paise / 100.0).toStringAsFixed(2));
  }

  static String normalizeStageToServer(String? raw) {
    final stage = DealStage.fromValue(raw);
    switch (stage) {
      case DealStage.siteVisitedRfq:
        return 'Site Visit';
      case DealStage.confirmedWorking:
        return 'Order Ok / Working';
      default:
        return stage.dbValue;
    }
  }

  static String? normalizeLostReason(String? raw) {
    final clean = (raw ?? '').trim();
    if (clean.isEmpty) return null;
    final prefix = clean.split('·').first.trim();
    for (final candidate in allowedLostReasons) {
      if (candidate.toLowerCase() == clean.toLowerCase() ||
          candidate.toLowerCase() == prefix.toLowerCase()) {
        return candidate;
      }
    }
    return 'Other';
  }

  static String? _sanitizeGstin(Object? raw) {
    final s = (raw ?? '').toString().trim().toUpperCase();
    if (s.isEmpty) return null;
    return RegExp(r'^[0-9]{2}[A-Z0-9]{13}$').hasMatch(s) ? s : null;
  }

  static String? _dateOnly(Object? raw) {
    final s = (raw ?? '').toString().trim();
    if (s.isEmpty) return null;
    return s.length >= 10 ? s.substring(0, 10) : s;
  }

  static Map<String, dynamic> toHarvaClientUpdate(
    Map<String, dynamic> payload,
  ) {
    final rawPhone = (payload['phone'] ?? '').toString().trim();
    final normPhone = ContactUtils.normalizePhone(rawPhone);
    return {
      'name': (payload['name'] ?? '').toString().trim(),
      'phone': normPhone.isNotEmpty ? normPhone : rawPhone,
      'company_name': _emptyToNull(payload['company_name']),
      'site_address': _emptyToNull(payload['locality']),
      'gst_number': _sanitizeGstin(payload['gstin']),
      'is_deleted': (payload['is_deleted'] as bool?) ?? false,
      'deleted_at': payload['deleted_at'],
    };
  }

  static Map<String, dynamic> toHarvaClientInsert(
    Map<String, dynamic> payload,
  ) {
    return {
      'id': payload['id'],
      ...toHarvaClientUpdate(payload),
      if (payload['created_at'] != null) 'created_at': payload['created_at'],
    };
  }

  static Map<String, dynamic> toHarvaDealUpdate(
    Map<String, dynamic> payload, {
    required bool includeAdditive,
  }) {
    final stage = normalizeStageToServer(payload['stage'] as String?);
    final quotedPaise = (payload['quoted_amount_paise'] as num?)?.toInt() ?? 0;
    final confirmedPaise =
        (payload['confirmed_amount_paise'] as num?)?.toInt() ?? 0;
    final effectivePaise = confirmedPaise > 0 ? confirmedPaise : quotedPaise;

    final rawExtRef = (payload['external_quote_ref'] ?? '').toString().trim();
    final quoteLink = ContactUtils.secureHttpsUrl(rawExtRef);
    var notesText = (payload['notes'] ?? '').toString().trim();
    if (!includeAdditive && rawExtRef.isNotEmpty && quoteLink == null) {
      final tag = '[Quote Ref: $rawExtRef]';
      if (!notesText.contains(tag)) {
        notesText = notesText.isEmpty ? tag : '$notesText\n$tag';
      }
    }

    final map = <String, dynamic>{
      'client_id': payload['client_id'],
      'work_title': (payload['work_title'] ?? '').toString().trim(),
      'measurements_notes': notesText.isEmpty ? null : notesText,
      'stage': stage,
      'quote_amount': paiseToRupees(effectivePaise),
      'next_followup_date': stage == 'Completed'
          ? null
          : _dateOnly(payload['next_followup_date']),
      'quote_link': quoteLink,
      'lost_reason': stage == 'Lost'
          ? normalizeLostReason(payload['lost_reason'] as String?)
          : null,
      'is_deleted': (payload['is_deleted'] as bool?) ?? false,
      'deleted_at': payload['deleted_at'],
    };

    if (includeAdditive) {
      map['reminder_time'] = payload['reminder_time'];
      map['external_quote_ref'] = rawExtRef.isEmpty ? null : rawExtRef;
      map['confirmed_amount'] = paiseToRupees(confirmedPaise);
      map['amount_locked'] = (payload['amount_locked'] as bool?) ?? false;
    }
    return map;
  }

  static Map<String, dynamic> toHarvaDealInsert(
    Map<String, dynamic> payload, {
    required bool includeAdditive,
  }) {
    final receivedPaise =
        (payload['received_amount_paise'] as num?)?.toInt() ?? 0;
    return {
      'id': payload['id'],
      ...toHarvaDealUpdate(payload, includeAdditive: includeAdditive),
      if (receivedPaise > 0) 'advance_paid': paiseToRupees(receivedPaise),
      if (payload['created_at'] != null) 'created_at': payload['created_at'],
    };
  }

  static Map<String, dynamic> toHarvaActivityInsert(
    Map<String, dynamic> payload,
  ) {
    return {
      'id': payload['id'],
      'deal_id': payload['deal_id'],
      'activity_type': (payload['activity_type'] ?? 'Note').toString(),
      'note': (payload['note'] ?? '').toString(),
      if (payload['created_at'] != null) 'created_at': payload['created_at'],
    };
  }

  static Map<String, dynamic> toHarvaPaymentInsert(
    Map<String, dynamic> payload,
  ) {
    final paise = (payload['amount_paise'] as num).toInt();
    return {
      'id': payload['id'],
      'deal_id': payload['deal_id'],
      'amount': paiseToRupees(paise),
      'payment_mode': payload['payment_mode'],
      'payment_date': _dateOnly(payload['payment_date']),
      'reference_note': _emptyToNull(payload['reference_note']),
      'receipt_number': payload['receipt_number'],
      if (payload['created_at'] != null) 'created_at': payload['created_at'],
    };
  }

  static Map<String, dynamic> fromHarvaClientRow(
    Map<String, dynamic> row, {
    String workspaceId = harvaSharedWorkspaceId,
  }) {
    final created =
        (row['created_at'] ?? DateTime.now().toUtc().toIso8601String())
            .toString();
    final updated = (row['updated_at'] ?? created).toString();
    return {
      'id': row['id'],
      'workspace_id': workspaceId,
      'name': (row['name'] ?? '').toString(),
      'phone': (row['phone'] ?? '').toString(),
      'locality': (row['site_address'] ?? '').toString(),
      'company_name': (row['company_name'] ?? '').toString(),
      'gstin': (row['gst_number'] ?? '').toString(),
      'is_deleted': (row['is_deleted'] as bool?) ?? false,
      'deleted_at': row['deleted_at'],
      'created_at': created,
      'updated_at': updated,
    };
  }

  static Map<String, dynamic> fromHarvaDealRow(
    Map<String, dynamic> row, {
    String workspaceId = harvaSharedWorkspaceId,
  }) {
    final stage = DealStage.fromValue(row['stage'] as String?);
    final quotePaise = rupeesToPaise(row['quote_amount']);
    final explicitConfirmedPaise =
        row.containsKey('confirmed_amount') && row['confirmed_amount'] != null
        ? rupeesToPaise(row['confirmed_amount'])
        : null;
    final isConfirmedStage =
        stage == DealStage.confirmedWorking || stage == DealStage.completed;
    final confirmedPaise =
        explicitConfirmedPaise ?? (isConfirmedStage ? quotePaise : 0);
    final receivedPaise = rupeesToPaise(row['advance_paid']);
    final created =
        (row['created_at'] ?? DateTime.now().toUtc().toIso8601String())
            .toString();
    final updated = (row['updated_at'] ?? created).toString();

    return {
      'id': row['id'],
      'workspace_id': workspaceId,
      'client_id': row['client_id'],
      'work_title': (row['work_title'] ?? '').toString(),
      'stage': stage.dbValue,
      'quoted_amount_paise': quotePaise,
      'confirmed_amount_paise': confirmedPaise,
      'amount_locked': (row['amount_locked'] as bool?) ?? isConfirmedStage,
      'received_amount_paise': receivedPaise,
      'external_quote_ref':
          (row['external_quote_ref'] ?? row['quote_link'] ?? '').toString(),
      'notes': (row['measurements_notes'] ?? '').toString(),
      'lost_reason': (row['lost_reason'] ?? '').toString(),
      'next_followup_date': _dateOnly(row['next_followup_date']),
      'reminder_time': row['reminder_time'],
      'is_deleted': (row['is_deleted'] as bool?) ?? false,
      'deleted_at': row['deleted_at'],
      'created_at': created,
      'updated_at': updated,
    };
  }

  static Map<String, dynamic> fromHarvaActivityRow(
    Map<String, dynamic> row, {
    String workspaceId = harvaSharedWorkspaceId,
  }) {
    final created =
        (row['created_at'] ?? DateTime.now().toUtc().toIso8601String())
            .toString();
    return {
      'id': row['id'],
      'workspace_id': workspaceId,
      'deal_id': row['deal_id'],
      'activity_type': (row['activity_type'] ?? 'Note').toString(),
      'note': (row['note'] ?? '').toString(),
      'created_at': created,
    };
  }

  static Map<String, dynamic> fromHarvaPaymentRow(
    Map<String, dynamic> row, {
    String workspaceId = harvaSharedWorkspaceId,
  }) {
    final created =
        (row['created_at'] ?? DateTime.now().toUtc().toIso8601String())
            .toString();
    return {
      'id': row['id'],
      'workspace_id': workspaceId,
      'deal_id': row['deal_id'],
      'amount_paise': rupeesToPaise(row['amount']),
      'payment_mode': (row['payment_mode'] ?? 'UPI').toString(),
      'payment_date':
          _dateOnly(row['payment_date']) ?? created.substring(0, 10),
      'reference_note': (row['reference_note'] ?? '').toString(),
      'receipt_number': (row['receipt_number'] ?? '').toString(),
      'created_at': created,
    };
  }

  static String? _emptyToNull(Object? value) {
    final s = (value ?? '').toString().trim();
    return s.isEmpty ? null : s;
  }
}

class SupabaseSyncGateway implements RemoteSyncGateway {
  SupabaseSyncGateway(this.client);

  final SupabaseClient client;

  @override
  Future<void> upsertRow(String table, Map<String, dynamic> payload) async {
    await client.from(table).upsert(payload);
  }

  @override
  Future<void> insertIdempotent(
    String table,
    Map<String, dynamic> payload,
  ) async {
    await client
        .from(table)
        .upsert(payload, onConflict: 'id', ignoreDuplicates: true);
  }

  @override
  Future<Map<String, List<Map<String, dynamic>>>> pullWorkspace(
    String workspaceId,
    String userId,
  ) async {
    final results = await Future.wait([
      client.from('workspaces').select().eq('id', workspaceId),
      client.from('user_preferences').select().eq('user_id', userId),
      client.from('clients').select().eq('workspace_id', workspaceId),
      client.from('deals').select().eq('workspace_id', workspaceId),
      client.from('deal_activities').select().eq('workspace_id', workspaceId),
      client.from('deal_payments').select().eq('workspace_id', workspaceId),
    ]);
    return {
      'workspaces': List<Map<String, dynamic>>.from(results[0] as List),
      'user_preferences': List<Map<String, dynamic>>.from(results[1] as List),
      'clients': List<Map<String, dynamic>>.from(results[2] as List),
      'deals': List<Map<String, dynamic>>.from(results[3] as List),
      'deal_activities': List<Map<String, dynamic>>.from(results[4] as List),
      'deal_payments': List<Map<String, dynamic>>.from(results[5] as List),
    };
  }
}

class HarvaSupabaseSyncGateway implements RemoteSyncGateway {
  HarvaSupabaseSyncGateway(SupabaseClient client)
    : _api = SupabaseHarvaRemoteApi(client);

  HarvaSupabaseSyncGateway.withApi(HarvaRemoteApi api) : _api = api;

  final HarvaRemoteApi _api;
  bool _supportsAdditiveDeals = true;
  bool _supportsSettingsTable = true;

  static bool _isJwtAuthError(PostgrestException e) {
    final code = (e.code ?? '').trim();
    final msg = e.message.toLowerCase();
    return code == '401' ||
        code == 'PGRST301' ||
        code == 'PGRST302' ||
        code == 'PGRST303' ||
        msg.contains('jwt expired') ||
        msg.contains('invalid jwt');
  }

  static bool _isMissingOrRestrictedAdditiveColumn(PostgrestException e) {
    if (_isJwtAuthError(e)) return false;
    final code = (e.code ?? '').trim();
    final msg = e.message.toLowerCase();
    return code == '42703' ||
        code == 'PGRST204' ||
        code == '42501' ||
        code == '403' ||
        msg.contains('permission denied');
  }

  static bool _isOptionalTableUnavailable(PostgrestException e) {
    if (_isJwtAuthError(e)) return false;
    final code = (e.code ?? '').trim();
    final msg = e.message.toLowerCase();
    return code == '42P01' ||
        code == 'PGRST205' ||
        code == '42501' ||
        code == '403' ||
        msg.contains('permission denied') ||
        msg.contains('could not find');
  }

  @override
  Future<void> upsertRow(String table, Map<String, dynamic> payload) async {
    if (table == 'workspaces') {
      await _upsertOptionalSetting('workspace:shared', {
        ...payload,
        'id': HarvaSchemaAdapter.harvaSharedWorkspaceId,
      });
      return;
    }
    if (table == 'user_preferences') {
      await _upsertOptionalSetting('prefs:${payload['user_id']}', payload);
      return;
    }
    if (table == 'clients') {
      final id = payload['id'] as String;
      final existing = await _api.existsById('clients', id);
      if (existing) {
        await _api.updateRowById(
          'clients',
          id,
          HarvaSchemaAdapter.toHarvaClientUpdate(payload),
        );
      } else {
        try {
          await _api.insertRow(
            'clients',
            HarvaSchemaAdapter.toHarvaClientInsert(payload),
          );
        } on PostgrestException catch (e) {
          if (e.code == '23505' && await _api.existsById('clients', id)) {
            await _api.updateRowById(
              'clients',
              id,
              HarvaSchemaAdapter.toHarvaClientUpdate(payload),
            );
            return;
          }
          rethrow;
        }
      }
      return;
    }
    if (table == 'deals') {
      final id = payload['id'] as String;
      final existing = await _api.existsById('deals', id);
      try {
        if (existing) {
          await _api.updateRowById(
            'deals',
            id,
            HarvaSchemaAdapter.toHarvaDealUpdate(
              payload,
              includeAdditive: _supportsAdditiveDeals,
            ),
          );
        } else {
          await _api.insertRow(
            'deals',
            HarvaSchemaAdapter.toHarvaDealInsert(
              payload,
              includeAdditive: _supportsAdditiveDeals,
            ),
          );
        }
      } on PostgrestException catch (e) {
        if (_supportsAdditiveDeals && _isMissingOrRestrictedAdditiveColumn(e)) {
          _supportsAdditiveDeals = false;
          if (existing) {
            await _api.updateRowById(
              'deals',
              id,
              HarvaSchemaAdapter.toHarvaDealUpdate(
                payload,
                includeAdditive: false,
              ),
            );
          } else {
            await _api.insertRow(
              'deals',
              HarvaSchemaAdapter.toHarvaDealInsert(
                payload,
                includeAdditive: false,
              ),
            );
          }
          return;
        }
        rethrow;
      }
      return;
    }
  }

  @override
  Future<void> insertIdempotent(
    String table,
    Map<String, dynamic> payload,
  ) async {
    final mapped = switch (table) {
      'deal_activities' => HarvaSchemaAdapter.toHarvaActivityInsert(payload),
      'deal_payments' => HarvaSchemaAdapter.toHarvaPaymentInsert(payload),
      _ => payload,
    };
    try {
      await _api.insertRow(table, mapped);
    } on PostgrestException catch (e) {
      if (e.code == '23505' &&
          await _api.existsById(table, payload['id'] as String)) {
        return;
      }
      rethrow;
    }
  }

  Future<void> _upsertOptionalSetting(
    String id,
    Map<String, dynamic> payload,
  ) async {
    if (!_supportsSettingsTable) return;
    try {
      final exists = await _api.existsById('crm_app_settings', id);
      if (exists) {
        await _api.updateRowById('crm_app_settings', id, {'payload': payload});
      } else {
        await _api.insertRow('crm_app_settings', {
          'id': id,
          'payload': payload,
        });
      }
    } on PostgrestException catch (e) {
      if (_isOptionalTableUnavailable(e)) {
        _supportsSettingsTable = false;
        return;
      }
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> _fetchAllPages(String table) async {
    const pageSize = 500;
    final rows = <Map<String, dynamic>>[];
    var offset = 0;
    while (true) {
      try {
        final page = await _api.fetchPage(
          table,
          from: offset,
          to: offset + pageSize - 1,
        );
        rows.addAll(page);
        if (page.length < pageSize) break;
        offset += pageSize;
      } on PostgrestException catch (e) {
        throw SyncTableException(table, e);
      }
    }
    return rows;
  }

  @override
  Future<Map<String, List<Map<String, dynamic>>>> pullWorkspace(
    String workspaceId,
    String userId,
  ) async {
    final rawResults = await Future.wait([
      _fetchAllPages('clients'),
      _fetchAllPages('deals'),
      _fetchAllPages('deal_activities'),
      _fetchAllPages('deal_payments'),
    ]);

    final workspaces = <Map<String, dynamic>>[];
    final prefs = <Map<String, dynamic>>[];
    if (_supportsSettingsTable) {
      try {
        final settings = await _api.selectColumns(
          'crm_app_settings',
          'id, payload',
        );
        for (final row in settings) {
          final id = (row['id'] ?? '').toString();
          final body = row['payload'];
          if (body is! Map) continue;
          final map = Map<String, dynamic>.from(body);
          if (id == 'workspace:shared') {
            workspaces.add({...map, 'id': workspaceId});
          } else if (id == 'prefs:$userId') {
            prefs.add({...map, 'user_id': userId, 'workspace_id': workspaceId});
          }
        }
      } on PostgrestException catch (e) {
        if (_isOptionalTableUnavailable(e)) {
          _supportsSettingsTable = false;
        } else {
          rethrow;
        }
      }
    }

    return {
      'workspaces': workspaces,
      'user_preferences': prefs,
      'clients': rawResults[0]
          .map(
            (r) => HarvaSchemaAdapter.fromHarvaClientRow(
              r,
              workspaceId: workspaceId,
            ),
          )
          .toList(),
      'deals': rawResults[1]
          .map(
            (r) => HarvaSchemaAdapter.fromHarvaDealRow(
              r,
              workspaceId: workspaceId,
            ),
          )
          .toList(),
      'deal_activities': rawResults[2]
          .map(
            (r) => HarvaSchemaAdapter.fromHarvaActivityRow(
              r,
              workspaceId: workspaceId,
            ),
          )
          .toList(),
      'deal_payments': rawResults[3]
          .map(
            (r) => HarvaSchemaAdapter.fromHarvaPaymentRow(
              r,
              workspaceId: workspaceId,
            ),
          )
          .toList(),
    };
  }
}

class SyncResult {
  const SyncResult({
    required this.syncedCount,
    required this.remainingCount,
    this.error,
    this.rawError,
  });

  final int syncedCount;
  final int remainingCount;
  final String? error;
  final Object? rawError;
}

class SyncEngine {
  SyncEngine({required this.db, required this.gateway});

  final AppDatabase db;
  final RemoteSyncGateway gateway;

  Future<SyncResult> syncNow({
    required String workspaceId,
    required String userId,
    bool pullAfterDrain = true,
  }) async {
    final queue =
        await (db.select(db.syncOutbox)
              ..where((t) => t.workspaceId.equals(workspaceId))
              ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
            .get();

    var synced = 0;
    for (final op in queue) {
      try {
        final payload = Map<String, dynamic>.from(
          jsonDecode(op.payloadJson) as Map,
        );
        if (op.operationType == 'insert') {
          await gateway.insertIdempotent(op.entityTable, payload);
        } else {
          await gateway.upsertRow(op.entityTable, payload);
        }
        await (db.delete(db.syncOutbox)..where((t) => t.id.equals(op.id))).go();
        synced++;
      } catch (error) {
        final wrapped = error is SyncTableException
            ? error
            : SyncTableException(op.entityTable, error);
        await (db.update(
          db.syncOutbox,
        )..where((t) => t.id.equals(op.id))).write(
          SyncOutboxCompanion(
            retryCount: Value(op.retryCount + 1),
            lastError: Value(ContactUtils.friendlyError(wrapped)),
          ),
        );
        final remaining = await (db.select(
          db.syncOutbox,
        )..where((t) => t.workspaceId.equals(workspaceId))).get();
        return SyncResult(
          syncedCount: synced,
          remainingCount: remaining.length,
          error: ContactUtils.friendlyError(wrapped),
          rawError: wrapped,
        );
      }
    }

    if (pullAfterDrain) {
      final remote = await gateway.pullWorkspace(workspaceId, userId);
      await _applyRemoteSnapshot(remote);
    }

    return SyncResult(syncedCount: synced, remainingCount: 0);
  }

  Future<void> _applyRemoteSnapshot(
    Map<String, List<Map<String, dynamic>>> remote,
  ) async {
    await db.transaction(() async {
      for (final row
          in remote['workspaces'] ?? const <Map<String, dynamic>>[]) {
        await db
            .into(db.workspaces)
            .insertOnConflictUpdate(
              WorkspacesCompanion.insert(
                id: row['id'] as String,
                companyName: Value(
                  (row['company_name'] as String?) ?? 'CRM TOOL',
                ),
                businessPhone: Value((row['business_phone'] as String?) ?? ''),
                businessAddress: Value(
                  (row['business_address'] as String?) ?? '',
                ),
                gstin: Value((row['gstin'] as String?) ?? ''),
                bankUpiDetails: Value(
                  (row['bank_upi_details'] as String?) ?? '',
                ),
                updatedAt: DateTime.parse(row['updated_at'] as String),
              ),
            );
      }

      for (final row
          in remote['user_preferences'] ?? const <Map<String, dynamic>>[]) {
        await db
            .into(db.userPreferences)
            .insertOnConflictUpdate(
              UserPreferencesCompanion.insert(
                userId: row['user_id'] as String,
                workspaceId: row['workspace_id'] as String,
                themeMode: Value((row['theme_mode'] as String?) ?? 'system'),
                compactMode: Value((row['compact_mode'] as bool?) ?? false),
                remindersEnabled: Value(
                  (row['reminders_enabled'] as bool?) ?? true,
                ),
                morningTime: Value((row['morning_time'] as String?) ?? '09:00'),
                afternoonTime: Value(
                  (row['afternoon_time'] as String?) ?? '14:00',
                ),
                eveningTime: Value((row['evening_time'] as String?) ?? '18:00'),
                morningEnabled: Value(
                  (row['morning_enabled'] as bool?) ?? true,
                ),
                afternoonEnabled: Value(
                  (row['afternoon_enabled'] as bool?) ?? true,
                ),
                eveningEnabled: Value(
                  (row['evening_enabled'] as bool?) ?? true,
                ),
                onboardingCompleted: Value(
                  (row['onboarding_completed'] as bool?) ?? false,
                ),
                updatedAt: DateTime.parse(row['updated_at'] as String),
              ),
            );
      }

      for (final row in remote['clients'] ?? const <Map<String, dynamic>>[]) {
        await db
            .into(db.clients)
            .insertOnConflictUpdate(
              ClientsCompanion.insert(
                id: row['id'] as String,
                workspaceId: row['workspace_id'] as String,
                name: row['name'] as String,
                phone: row['phone'] as String,
                locality: Value((row['locality'] as String?) ?? ''),
                companyName: Value((row['company_name'] as String?) ?? ''),
                gstin: Value((row['gstin'] as String?) ?? ''),
                isDeleted: Value((row['is_deleted'] as bool?) ?? false),
                deletedAt: Value(
                  row['deleted_at'] != null
                      ? DateTime.parse(row['deleted_at'] as String)
                      : null,
                ),
                createdAt: DateTime.parse(row['created_at'] as String),
                updatedAt: DateTime.parse(row['updated_at'] as String),
              ),
            );
      }

      for (final row in remote['deals'] ?? const <Map<String, dynamic>>[]) {
        final rawDate = row['next_followup_date'] as String?;
        final dateOnly = (rawDate != null && rawDate.length >= 10)
            ? rawDate.substring(0, 10)
            : rawDate;
        await db
            .into(db.deals)
            .insertOnConflictUpdate(
              DealsCompanion.insert(
                id: row['id'] as String,
                workspaceId: row['workspace_id'] as String,
                clientId: row['client_id'] as String,
                workTitle: row['work_title'] as String,
                stage: Value(
                  DealStage.fromValue(row['stage'] as String?).dbValue,
                ),
                quotedAmountPaise: Value(
                  (row['quoted_amount_paise'] as num?)?.toInt() ?? 0,
                ),
                confirmedAmountPaise: Value(
                  (row['confirmed_amount_paise'] as num?)?.toInt() ?? 0,
                ),
                amountLocked: Value((row['amount_locked'] as bool?) ?? false),
                receivedAmountPaise: Value(
                  (row['received_amount_paise'] as num?)?.toInt() ?? 0,
                ),
                externalQuoteRef: Value(
                  (row['external_quote_ref'] as String?) ?? '',
                ),
                notes: Value((row['notes'] as String?) ?? ''),
                lostReason: Value((row['lost_reason'] as String?) ?? ''),
                nextFollowupDate: Value(dateOnly),
                reminderTime: Value(row['reminder_time'] as String?),
                isDeleted: Value((row['is_deleted'] as bool?) ?? false),
                deletedAt: Value(
                  row['deleted_at'] != null
                      ? DateTime.parse(row['deleted_at'] as String)
                      : null,
                ),
                createdAt: DateTime.parse(row['created_at'] as String),
                updatedAt: DateTime.parse(row['updated_at'] as String),
              ),
            );
      }

      for (final row
          in remote['deal_activities'] ?? const <Map<String, dynamic>>[]) {
        await db
            .into(db.dealActivities)
            .insertOnConflictUpdate(
              DealActivitiesCompanion.insert(
                id: row['id'] as String,
                workspaceId: row['workspace_id'] as String,
                dealId: row['deal_id'] as String,
                activityType: row['activity_type'] as String,
                note: row['note'] as String,
                createdAt: DateTime.parse(row['created_at'] as String),
              ),
            );
      }

      for (final row
          in remote['deal_payments'] ?? const <Map<String, dynamic>>[]) {
        final rawPayDate = row['payment_date'] as String;
        final payDate = rawPayDate.length >= 10
            ? rawPayDate.substring(0, 10)
            : rawPayDate;
        await db
            .into(db.dealPayments)
            .insertOnConflictUpdate(
              DealPaymentsCompanion.insert(
                id: row['id'] as String,
                workspaceId: row['workspace_id'] as String,
                dealId: row['deal_id'] as String,
                amountPaise: (row['amount_paise'] as num).toInt(),
                paymentMode: row['payment_mode'] as String,
                paymentDate: payDate,
                referenceNote: Value((row['reference_note'] as String?) ?? ''),
                receiptNumber: row['receipt_number'] as String,
                createdAt: DateTime.parse(row['created_at'] as String),
              ),
            );
      }
    });
  }
}

/// Coalesces bursts of Supabase Realtime postgres_changes events into a single
/// debounced sync pull, scheduling at most one trailing run if events arrive
/// while a sync is already in flight.
class RealtimeDebouncer {
  RealtimeDebouncer({
    required this.onTrigger,
    this.delay = const Duration(milliseconds: 650),
  });

  final Future<void> Function() onTrigger;
  final Duration delay;

  Timer? _timer;
  bool _running = false;
  bool _dirtyDuringRun = false;
  bool _disposed = false;

  void schedule() {
    if (_disposed) return;
    if (_running) {
      _dirtyDuringRun = true;
      return;
    }
    _timer?.cancel();
    _timer = Timer(delay, () => unawaited(_fire()));
  }

  Future<void> _fire() async {
    if (_disposed || _running) return;
    _running = true;
    try {
      await onTrigger();
    } finally {
      _running = false;
      if (_dirtyDuringRun && !_disposed) {
        _dirtyDuringRun = false;
        schedule();
      }
    }
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
    _dirtyDuringRun = false;
  }

  void dispose() {
    _disposed = true;
    cancel();
  }
}

abstract class RealtimeSubscriptionHandle {
  Future<void> dispose();
}

class _SupabaseRealtimeHandle implements RealtimeSubscriptionHandle {
  _SupabaseRealtimeHandle(this._client, this._channel);

  final SupabaseClient _client;
  final RealtimeChannel _channel;
  bool _disposed = false;

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    try {
      await _client.removeChannel(_channel);
    } catch (_) {
      // Safe on offline shutdown or already-closed socket.
    }
  }
}

/// Subscribes to live Supabase Realtime changes across clients, deals,
/// deal_activities, and deal_payments so Android & Windows stay in sync.
class SupabaseRealtimeBridge {
  SupabaseRealtimeBridge._();

  static const List<String> watchedTables = [
    'clients',
    'deals',
    'deal_activities',
    'deal_payments',
  ];

  static RealtimeSubscriptionHandle subscribe({
    required SupabaseClient client,
    required String workspaceId,
    required RemoteBackendKind backendKind,
    required void Function(String table) onChange,
  }) {
    final channelName = 'crm-tool-sync-$workspaceId';
    final channel = client.channel(channelName);

    final filter = backendKind == RemoteBackendKind.multiTenant
        ? PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'workspace_id',
            value: workspaceId,
          )
        : null;

    for (final table in watchedTables) {
      channel.onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: table,
        filter: filter,
        callback: (_) => onChange(table),
      );
    }

    channel.subscribe();
    return _SupabaseRealtimeHandle(client, channel);
  }
}
