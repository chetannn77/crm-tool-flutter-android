import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models/crm_models.dart';
import '../../domain/models/deal_stage.dart';
import '../../domain/utils/date_utils.dart';
import '../../domain/utils/money_format.dart';
import '../local/app_database.dart';

class WorkspaceSnapshot {
  const WorkspaceSnapshot({
    required this.profile,
    required this.preferences,
    required this.clients,
    required this.deals,
    required this.activities,
    required this.payments,
    required this.pendingSyncCount,
  });

  final WorkspaceProfile profile;
  final AppPreferences preferences;
  final List<ClientModel> clients;
  final List<DealModel> deals;
  final List<DealActivityModel> activities;
  final List<DealPaymentModel> payments;
  final int pendingSyncCount;
}

class CrmRepository {
  CrmRepository(this.db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase db;
  final Uuid _uuid;

  String newId() => _uuid.v4();

  Future<WorkspaceSnapshot> loadWorkspace({
    required String workspaceId,
    required String userId,
  }) async {
    final wsRow = await (db.select(
      db.workspaces,
    )..where((t) => t.id.equals(workspaceId))).getSingleOrNull();
    final prefRow = await (db.select(
      db.userPreferences,
    )..where((t) => t.userId.equals(userId))).getSingleOrNull();

    final now = DateTime.now().toUtc();
    final profile = wsRow != null
        ? _mapWorkspace(wsRow)
        : WorkspaceProfile(id: workspaceId, updatedAt: now);

    final preferences = prefRow != null
        ? _mapPreferences(prefRow)
        : AppPreferences(
            userId: userId,
            workspaceId: workspaceId,
            updatedAt: now,
          );

    if (wsRow == null) {
      await db
          .into(db.workspaces)
          .insertOnConflictUpdate(
            WorkspacesCompanion.insert(
              id: profile.id,
              companyName: Value(profile.companyName),
              updatedAt: now,
            ),
          );
    }
    if (prefRow == null) {
      await db
          .into(db.userPreferences)
          .insertOnConflictUpdate(
            UserPreferencesCompanion.insert(
              userId: userId,
              workspaceId: workspaceId,
              updatedAt: now,
            ),
          );
    }

    final clientRows = await (db.select(
      db.clients,
    )..where((t) => t.workspaceId.equals(workspaceId))).get();
    final dealRows = await (db.select(
      db.deals,
    )..where((t) => t.workspaceId.equals(workspaceId))).get();
    final actRows = await (db.select(
      db.dealActivities,
    )..where((t) => t.workspaceId.equals(workspaceId))).get();
    final payRows = await (db.select(
      db.dealPayments,
    )..where((t) => t.workspaceId.equals(workspaceId))).get();
    final outboxRows = await (db.select(
      db.syncOutbox,
    )..where((t) => t.workspaceId.equals(workspaceId))).get();

    return WorkspaceSnapshot(
      profile: profile,
      preferences: preferences,
      clients: clientRows.map(_mapClient).toList(),
      deals: dealRows.map(_mapDeal).toList(),
      activities: actRows.map(_mapActivity).toList(),
      payments: payRows.map(_mapPayment).toList(),
      pendingSyncCount: outboxRows.length,
    );
  }

  Future<void> saveWorkspaceProfile(
    WorkspaceProfile profile, {
    bool queueSync = true,
  }) async {
    final now = DateTime.now().toUtc();
    final updated = profile.copyWith(updatedAt: now);
    await db.transaction(() async {
      await db
          .into(db.workspaces)
          .insertOnConflictUpdate(
            WorkspacesCompanion.insert(
              id: updated.id,
              companyName: Value(updated.displayName),
              businessPhone: Value(updated.businessPhone),
              businessAddress: Value(updated.businessAddress),
              gstin: Value(updated.gstin),
              bankUpiDetails: Value(updated.bankUpiDetails),
              updatedAt: now,
            ),
          );
      if (queueSync) {
        await _enqueue(
          workspaceId: updated.id,
          operationType: 'upsert',
          entityTable: 'workspaces',
          entityId: updated.id,
          payload: {
            'id': updated.id,
            'company_name': updated.displayName,
            'business_phone': updated.businessPhone.isEmpty
                ? null
                : updated.businessPhone,
            'business_address': updated.businessAddress.isEmpty
                ? null
                : updated.businessAddress,
            'gstin': updated.gstin.isEmpty ? null : updated.gstin.toUpperCase(),
            'bank_upi_details': updated.bankUpiDetails.isEmpty
                ? null
                : updated.bankUpiDetails,
            'updated_at': now.toIso8601String(),
          },
        );
      }
    });
  }

  Future<void> savePreferences(
    AppPreferences prefs, {
    bool queueSync = true,
  }) async {
    final now = DateTime.now().toUtc();
    await db.transaction(() async {
      await db
          .into(db.userPreferences)
          .insertOnConflictUpdate(
            UserPreferencesCompanion.insert(
              userId: prefs.userId,
              workspaceId: prefs.workspaceId,
              themeMode: Value(prefs.themeMode),
              compactMode: Value(prefs.compactMode),
              remindersEnabled: Value(prefs.schedule.enabled),
              morningTime: Value(prefs.schedule.morningTime),
              afternoonTime: Value(prefs.schedule.afternoonTime),
              eveningTime: Value(prefs.schedule.eveningTime),
              morningEnabled: Value(prefs.schedule.morningEnabled),
              afternoonEnabled: Value(prefs.schedule.afternoonEnabled),
              eveningEnabled: Value(prefs.schedule.eveningEnabled),
              onboardingCompleted: Value(prefs.onboardingCompleted),
              updatedAt: now,
            ),
          );
      if (queueSync) {
        await _enqueue(
          workspaceId: prefs.workspaceId,
          operationType: 'upsert',
          entityTable: 'user_preferences',
          entityId: prefs.userId,
          payload: {
            'user_id': prefs.userId,
            'workspace_id': prefs.workspaceId,
            'theme_mode': prefs.themeMode,
            'compact_mode': prefs.compactMode,
            'reminders_enabled': prefs.schedule.enabled,
            'morning_time': prefs.schedule.morningTime,
            'afternoon_time': prefs.schedule.afternoonTime,
            'evening_time': prefs.schedule.eveningTime,
            'morning_enabled': prefs.schedule.morningEnabled,
            'afternoon_enabled': prefs.schedule.afternoonEnabled,
            'evening_enabled': prefs.schedule.eveningEnabled,
            'onboarding_completed': prefs.onboardingCompleted,
            'updated_at': now.toIso8601String(),
          },
        );
      }
    });
  }

  Future<ClientModel> saveClient(
    ClientModel client, {
    bool queueSync = true,
  }) async {
    final now = DateTime.now().toUtc();
    final updated = client.copyWith(updatedAt: now);
    await db.transaction(() async {
      await db
          .into(db.clients)
          .insertOnConflictUpdate(
            ClientsCompanion.insert(
              id: updated.id,
              workspaceId: updated.workspaceId,
              name: updated.name.trim(),
              phone: updated.phone.trim(),
              locality: Value(updated.locality.trim()),
              companyName: Value(updated.companyName.trim()),
              gstin: Value(updated.gstin.trim().toUpperCase()),
              isDeleted: Value(updated.isDeleted),
              deletedAt: Value(updated.deletedAt),
              createdAt: updated.createdAt,
              updatedAt: now,
            ),
          );
      if (queueSync) {
        await _enqueue(
          workspaceId: updated.workspaceId,
          operationType: 'upsert',
          entityTable: 'clients',
          entityId: updated.id,
          payload: _clientPayload(updated),
        );
      }
    });
    return updated;
  }

  Future<DealModel> createQuickInquiry({
    required String workspaceId,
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
    final now = DateTime.now().toUtc();
    final today = AppDateUtils.dateKey(now);
    final dealId = newId();
    final clientId = existingClient?.id ?? newId();

    return db.transaction(() async {
      if (existingClient == null) {
        final client = ClientModel(
          id: clientId,
          workspaceId: workspaceId,
          name: (newClientName ?? '').trim(),
          phone: (newClientPhone ?? '').trim(),
          locality: locality.trim(),
          createdAt: now,
          updatedAt: now,
        );
        await db
            .into(db.clients)
            .insertOnConflictUpdate(
              ClientsCompanion.insert(
                id: client.id,
                workspaceId: client.workspaceId,
                name: client.name,
                phone: client.phone,
                locality: Value(client.locality),
                createdAt: now,
                updatedAt: now,
              ),
            );
        await _enqueue(
          workspaceId: workspaceId,
          operationType: 'upsert',
          entityTable: 'clients',
          entityId: client.id,
          payload: _clientPayload(client),
        );
      }

      final deal = DealModel(
        id: dealId,
        workspaceId: workspaceId,
        clientId: clientId,
        workTitle: workTitle.trim(),
        stage: DealStage.newInquiry,
        quotedAmountPaise: quotedAmountPaise,
        notes: notes.trim(),
        nextFollowupDate: followupDate ?? today,
        reminderTime: AppDateUtils.isValidTime(reminderTime)
            ? reminderTime
            : null,
        createdAt: now,
        updatedAt: now,
      );

      await db
          .into(db.deals)
          .insertOnConflictUpdate(
            DealsCompanion.insert(
              id: deal.id,
              workspaceId: deal.workspaceId,
              clientId: deal.clientId,
              workTitle: deal.workTitle,
              stage: Value(deal.stage.dbValue),
              quotedAmountPaise: Value(deal.quotedAmountPaise),
              notes: Value(deal.notes),
              nextFollowupDate: Value(deal.nextFollowupDate),
              reminderTime: Value(deal.reminderTime),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await _enqueue(
        workspaceId: workspaceId,
        operationType: 'upsert',
        entityTable: 'deals',
        entityId: deal.id,
        payload: _dealPayload(deal),
      );
      return deal;
    });
  }

  Future<DealModel> saveDeal(DealModel deal, {bool queueSync = true}) async {
    final now = DateTime.now().toUtc();
    final updated = deal.copyWith(
      clearFollowupDate: deal.stage.isClosed,
      clearReminderTime: deal.stage.isClosed,
      updatedAt: now,
    );
    await db.transaction(() async {
      await db
          .into(db.deals)
          .insertOnConflictUpdate(
            DealsCompanion.insert(
              id: updated.id,
              workspaceId: updated.workspaceId,
              clientId: updated.clientId,
              workTitle: updated.workTitle.trim(),
              stage: Value(updated.stage.dbValue),
              quotedAmountPaise: Value(updated.quotedAmountPaise),
              confirmedAmountPaise: Value(updated.confirmedAmountPaise),
              amountLocked: Value(updated.amountLocked),
              receivedAmountPaise: Value(updated.receivedAmountPaise),
              externalQuoteRef: Value(updated.externalQuoteRef),
              notes: Value(updated.notes),
              lostReason: Value(updated.lostReason),
              nextFollowupDate: Value(updated.nextFollowupDate),
              reminderTime: Value(updated.reminderTime),
              isDeleted: Value(updated.isDeleted),
              deletedAt: Value(updated.deletedAt),
              createdAt: updated.createdAt,
              updatedAt: now,
            ),
          );
      if (queueSync) {
        await _enqueue(
          workspaceId: updated.workspaceId,
          operationType: 'upsert',
          entityTable: 'deals',
          entityId: updated.id,
          payload: _dealPayload(updated),
        );
      }
    });
    return updated;
  }

  Future<DealModel> advanceDealStage({
    required DealModel deal,
    required DealStage targetStage,
    String lostReason = '',
  }) async {
    if (targetStage == deal.stage) return deal;
    if (targetStage == DealStage.lost && lostReason.trim().isEmpty) {
      throw const FormatException(
        'Provide a brief loss reason before marking Lost.',
      );
    }
    MoneyFormat.validateSettlement(
      targetStage: targetStage,
      effectiveAmountPaise: deal.effectiveAmountPaise,
      receivedAmountPaise: deal.receivedAmountPaise,
    );

    final today = AppDateUtils.dateKey(DateTime.now());
    final confirmedPaise =
        targetStage == DealStage.confirmedWorking &&
            deal.confirmedAmountPaise == 0 &&
            deal.quotedAmountPaise > 0
        ? deal.quotedAmountPaise
        : deal.confirmedAmountPaise;
    final locked =
        targetStage == DealStage.confirmedWorking && confirmedPaise > 0
        ? true
        : deal.amountLocked;

    final nextFollowup = targetStage.isClosed
        ? null
        : (targetStage == DealStage.quotationSent &&
              deal.nextFollowupDate == null)
        ? AppDateUtils.addDaysKey(today, 2)
        : deal.nextFollowupDate;

    final next = deal.copyWith(
      stage: targetStage,
      confirmedAmountPaise: confirmedPaise,
      amountLocked: locked,
      lostReason: targetStage == DealStage.lost ? lostReason.trim() : '',
      nextFollowupDate: nextFollowup,
      clearFollowupDate: targetStage.isClosed,
      clearReminderTime: targetStage.isClosed,
    );

    final saved = await saveDeal(next);
    await addActivity(
      workspaceId: deal.workspaceId,
      dealId: deal.id,
      activityType: 'Stage change',
      note:
          '${deal.stage.label} → ${targetStage.label}'
          '${targetStage == DealStage.lost ? ' · ${lostReason.trim()}' : ''}',
    );
    return saved;
  }

  Future<DealModel> updateFollowup({
    required DealModel deal,
    required String? nextFollowupDate,
    required String? reminderTime,
    required bool markDone,
  }) async {
    final next = deal.copyWith(
      nextFollowupDate: markDone ? null : nextFollowupDate,
      clearFollowupDate: markDone || nextFollowupDate == null,
      reminderTime: markDone ? null : reminderTime,
      clearReminderTime: markDone || !AppDateUtils.isValidTime(reminderTime),
    );
    final saved = await saveDeal(next);
    await addActivity(
      workspaceId: deal.workspaceId,
      dealId: deal.id,
      activityType: markDone ? 'Follow-up completed' : 'Follow-up reopened',
      note: markDone
          ? 'Follow-up marked done.'
          : 'Follow-up scheduled for ${AppDateUtils.formatDate(nextFollowupDate)}'
                '${AppDateUtils.isValidTime(reminderTime) ? ' at ${AppDateUtils.formatTime12(reminderTime)}' : ''}.',
    );
    return saved;
  }

  Future<DealActivityModel> addActivity({
    required String workspaceId,
    required String dealId,
    required String activityType,
    required String note,
  }) async {
    final now = DateTime.now().toUtc();
    final activity = DealActivityModel(
      id: newId(),
      workspaceId: workspaceId,
      dealId: dealId,
      activityType: activityType.trim(),
      note: note.trim(),
      createdAt: now,
    );
    await db.transaction(() async {
      await db
          .into(db.dealActivities)
          .insertOnConflictUpdate(
            DealActivitiesCompanion.insert(
              id: activity.id,
              workspaceId: workspaceId,
              dealId: dealId,
              activityType: activity.activityType,
              note: activity.note,
              createdAt: now,
            ),
          );
      await _enqueue(
        workspaceId: workspaceId,
        operationType: 'insert',
        entityTable: 'deal_activities',
        entityId: activity.id,
        payload: {
          'id': activity.id,
          'workspace_id': workspaceId,
          'deal_id': dealId,
          'activity_type': activity.activityType,
          'note': activity.note,
          'created_at': now.toIso8601String(),
        },
      );
    });
    return activity;
  }

  Future<DealPaymentModel> recordPayment({
    required DealModel deal,
    required int amountPaise,
    required String paymentMode,
    required String paymentDate,
    String referenceNote = '',
  }) async {
    if (amountPaise <= 0) {
      throw const FormatException('Payment amount must be greater than zero.');
    }
    final now = DateTime.now().toUtc();
    final id = newId();
    final receipt = 'RCPT-${id.substring(0, 8).toUpperCase()}';
    final payment = DealPaymentModel(
      id: id,
      workspaceId: deal.workspaceId,
      dealId: deal.id,
      amountPaise: amountPaise,
      paymentMode: paymentMode,
      paymentDate: paymentDate,
      referenceNote: referenceNote.trim(),
      receiptNumber: receipt,
      createdAt: now,
    );

    await db.transaction(() async {
      await db
          .into(db.dealPayments)
          .insert(
            DealPaymentsCompanion.insert(
              id: payment.id,
              workspaceId: payment.workspaceId,
              dealId: payment.dealId,
              amountPaise: payment.amountPaise,
              paymentMode: payment.paymentMode,
              paymentDate: payment.paymentDate,
              referenceNote: Value(payment.referenceNote),
              receiptNumber: payment.receiptNumber,
              createdAt: now,
            ),
          );
      await (db.update(db.deals)..where((t) => t.id.equals(deal.id))).write(
        DealsCompanion(
          receivedAmountPaise: Value(deal.receivedAmountPaise + amountPaise),
          updatedAt: Value(now),
        ),
      );
      await _enqueue(
        workspaceId: deal.workspaceId,
        operationType: 'insert',
        entityTable: 'deal_payments',
        entityId: payment.id,
        payload: {
          'id': payment.id,
          'workspace_id': payment.workspaceId,
          'deal_id': payment.dealId,
          'amount_paise': payment.amountPaise,
          'payment_mode': payment.paymentMode,
          'payment_date': payment.paymentDate,
          'reference_note': payment.referenceNote.isEmpty
              ? null
              : payment.referenceNote,
          'receipt_number': payment.receiptNumber,
          'created_at': now.toIso8601String(),
        },
      );
      final actId = newId();
      final actNote =
          'Received ${MoneyFormat.formatInr(amountPaise)} via $paymentMode · $receipt';
      await db
          .into(db.dealActivities)
          .insert(
            DealActivitiesCompanion.insert(
              id: actId,
              workspaceId: deal.workspaceId,
              dealId: deal.id,
              activityType: 'Payment',
              note: actNote,
              createdAt: now,
            ),
          );
      await _enqueue(
        workspaceId: deal.workspaceId,
        operationType: 'insert',
        entityTable: 'deal_activities',
        entityId: actId,
        payload: {
          'id': actId,
          'workspace_id': deal.workspaceId,
          'deal_id': deal.id,
          'activity_type': 'Payment',
          'note': actNote,
          'created_at': now.toIso8601String(),
        },
      );
    });
    return payment;
  }

  Future<void> _enqueue({
    required String workspaceId,
    required String operationType,
    required String entityTable,
    required String entityId,
    required Map<String, dynamic> payload,
  }) async {
    await db
        .into(db.syncOutbox)
        .insert(
          SyncOutboxCompanion.insert(
            id: newId(),
            workspaceId: workspaceId,
            operationType: operationType,
            entityTable: entityTable,
            entityId: entityId,
            payloadJson: jsonEncode(payload),
            createdAt: DateTime.now().toUtc(),
          ),
        );
  }

  Map<String, dynamic> _clientPayload(ClientModel c) => {
    'id': c.id,
    'workspace_id': c.workspaceId,
    'name': c.name.trim(),
    'phone': c.phone.trim(),
    'locality': c.locality.trim().isEmpty ? null : c.locality.trim(),
    'company_name': c.companyName.trim().isEmpty ? null : c.companyName.trim(),
    'gstin': c.gstin.trim().isEmpty ? null : c.gstin.trim().toUpperCase(),
    'is_deleted': c.isDeleted,
    'deleted_at': c.deletedAt?.toUtc().toIso8601String(),
    'created_at': c.createdAt.toUtc().toIso8601String(),
    'updated_at': c.updatedAt.toUtc().toIso8601String(),
  };

  Map<String, dynamic> _dealPayload(DealModel d) => {
    'id': d.id,
    'workspace_id': d.workspaceId,
    'client_id': d.clientId,
    'work_title': d.workTitle.trim(),
    'stage': d.stage.dbValue,
    'quoted_amount_paise': d.quotedAmountPaise,
    'confirmed_amount_paise': d.confirmedAmountPaise,
    'amount_locked': d.amountLocked,
    'received_amount_paise': d.receivedAmountPaise,
    'external_quote_ref': d.externalQuoteRef.trim().isEmpty
        ? null
        : d.externalQuoteRef.trim(),
    'notes': d.notes.trim().isEmpty ? null : d.notes.trim(),
    'lost_reason': d.lostReason.trim().isEmpty ? null : d.lostReason.trim(),
    'next_followup_date': d.nextFollowupDate,
    'reminder_time': d.reminderTime,
    'is_deleted': d.isDeleted,
    'deleted_at': d.deletedAt?.toUtc().toIso8601String(),
    'created_at': d.createdAt.toUtc().toIso8601String(),
    'updated_at': d.updatedAt.toUtc().toIso8601String(),
  };

  WorkspaceProfile _mapWorkspace(Workspace r) => WorkspaceProfile(
    id: r.id,
    companyName: r.companyName,
    businessPhone: r.businessPhone,
    businessAddress: r.businessAddress,
    gstin: r.gstin,
    bankUpiDetails: r.bankUpiDetails,
    updatedAt: r.updatedAt,
  );

  AppPreferences _mapPreferences(UserPreference r) => AppPreferences(
    userId: r.userId,
    workspaceId: r.workspaceId,
    themeMode: r.themeMode,
    compactMode: r.compactMode,
    onboardingCompleted: r.onboardingCompleted,
    schedule: ReminderSchedule(
      enabled: r.remindersEnabled,
      morningTime: r.morningTime,
      afternoonTime: r.afternoonTime,
      eveningTime: r.eveningTime,
      morningEnabled: r.morningEnabled,
      afternoonEnabled: r.afternoonEnabled,
      eveningEnabled: r.eveningEnabled,
    ),
    updatedAt: r.updatedAt,
  );

  ClientModel _mapClient(Client r) => ClientModel(
    id: r.id,
    workspaceId: r.workspaceId,
    name: r.name,
    phone: r.phone,
    locality: r.locality,
    companyName: r.companyName,
    gstin: r.gstin,
    isDeleted: r.isDeleted,
    deletedAt: r.deletedAt,
    createdAt: r.createdAt,
    updatedAt: r.updatedAt,
  );

  DealModel _mapDeal(Deal r) => DealModel(
    id: r.id,
    workspaceId: r.workspaceId,
    clientId: r.clientId,
    workTitle: r.workTitle,
    stage: DealStage.fromValue(r.stage),
    quotedAmountPaise: r.quotedAmountPaise,
    confirmedAmountPaise: r.confirmedAmountPaise,
    amountLocked: r.amountLocked,
    receivedAmountPaise: r.receivedAmountPaise,
    externalQuoteRef: r.externalQuoteRef,
    notes: r.notes,
    lostReason: r.lostReason,
    nextFollowupDate: r.nextFollowupDate,
    reminderTime: r.reminderTime,
    isDeleted: r.isDeleted,
    deletedAt: r.deletedAt,
    createdAt: r.createdAt,
    updatedAt: r.updatedAt,
  );

  DealActivityModel _mapActivity(DealActivity r) => DealActivityModel(
    id: r.id,
    workspaceId: r.workspaceId,
    dealId: r.dealId,
    activityType: r.activityType,
    note: r.note,
    createdAt: r.createdAt,
  );

  DealPaymentModel _mapPayment(DealPayment r) => DealPaymentModel(
    id: r.id,
    workspaceId: r.workspaceId,
    dealId: r.dealId,
    amountPaise: r.amountPaise,
    paymentMode: r.paymentMode,
    paymentDate: r.paymentDate,
    referenceNote: r.referenceNote,
    receiptNumber: r.receiptNumber,
    createdAt: r.createdAt,
  );
}
