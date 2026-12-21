import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/local/app_database.dart';
import '../data/repositories/crm_repository.dart';
import '../domain/models/crm_models.dart';
import '../domain/models/deal_stage.dart';
import '../domain/utils/date_utils.dart';

class BackupService {
  BackupService._();

  static const String snapshotFormat = 'crm-tool-flutter-v1';

  static String escapeCsvCell(Object? value) {
    var text = (value ?? '').toString();
    if (RegExp(
      r'^[\s\u200B-\u200D\uFEFF]*[=+\-@＝＋－＠]|^[\t\r\n]',
    ).hasMatch(text)) {
      text = "'$text";
    }
    return '"${text.replaceAll('"', '""')}"';
  }

  static String buildCsv({
    required List<ClientModel> clients,
    required List<DealModel> deals,
  }) {
    const headers = [
      'Client Name',
      'Phone',
      'Locality',
      'Work Title',
      'Stage',
      'Quoted / Confirmed (INR)',
      'Received (INR)',
      'Pending Balance (INR)',
      'Next Follow-up',
      'Reminder Time',
      'Notes',
      'Client ID',
      'Deal ID',
    ];
    final lines = <String>[headers.map(escapeCsvCell).join(',')];

    final activeClients = clients.where((c) => !c.isDeleted).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    final dealsByClient = <String, List<DealModel>>{};
    for (final deal in deals.where((d) => !d.isDeleted)) {
      dealsByClient.putIfAbsent(deal.clientId, () => []).add(deal);
    }

    String amount(int paise) => (paise / 100.0).toStringAsFixed(2);

    for (final client in activeClients) {
      final list = dealsByClient[client.id];
      if (list == null || list.isEmpty) {
        lines.add(
          [
            client.name,
            client.phone,
            client.locality,
            '',
            '',
            '',
            '',
            '',
            '',
            '',
            '',
            client.id,
            '',
          ].map(escapeCsvCell).join(','),
        );
      } else {
        for (final deal in list) {
          lines.add(
            [
              client.name,
              client.phone,
              client.locality,
              deal.workTitle,
              deal.stage.label,
              amount(deal.effectiveAmountPaise),
              amount(deal.receivedAmountPaise),
              amount(deal.pendingPaise),
              deal.nextFollowupDate ?? '',
              deal.reminderTime ?? '',
              deal.notes,
              client.id,
              deal.id,
            ].map(escapeCsvCell).join(','),
          );
        }
      }
    }

    return '${lines.join('\r\n')}\r\n';
  }

  static Map<String, dynamic> buildJsonSnapshot(WorkspaceSnapshot snap) {
    return {
      'format': snapshotFormat,
      'exported_at': DateTime.now().toUtc().toIso8601String(),
      'workspace': {
        'id': snap.profile.id,
        'company_name': snap.profile.companyName,
        'business_phone': snap.profile.businessPhone,
        'business_address': snap.profile.businessAddress,
        'gstin': snap.profile.gstin,
        'bank_upi_details': snap.profile.bankUpiDetails,
      },
      'records': {
        'clients': snap.clients
            .map(
              (c) => {
                'id': c.id,
                'name': c.name,
                'phone': c.phone,
                'locality': c.locality,
                'company_name': c.companyName,
                'gstin': c.gstin,
                'is_deleted': c.isDeleted,
                'deleted_at': c.deletedAt?.toUtc().toIso8601String(),
                'created_at': c.createdAt.toUtc().toIso8601String(),
                'updated_at': c.updatedAt.toUtc().toIso8601String(),
              },
            )
            .toList(),
        'deals': snap.deals
            .map(
              (d) => {
                'id': d.id,
                'client_id': d.clientId,
                'work_title': d.workTitle,
                'stage': d.stage.dbValue,
                'quoted_amount_paise': d.quotedAmountPaise,
                'confirmed_amount_paise': d.confirmedAmountPaise,
                'amount_locked': d.amountLocked,
                'received_amount_paise': d.receivedAmountPaise,
                'external_quote_ref': d.externalQuoteRef,
                'notes': d.notes,
                'lost_reason': d.lostReason,
                'next_followup_date': d.nextFollowupDate,
                'reminder_time': d.reminderTime,
                'is_deleted': d.isDeleted,
                'deleted_at': d.deletedAt?.toUtc().toIso8601String(),
                'created_at': d.createdAt.toUtc().toIso8601String(),
                'updated_at': d.updatedAt.toUtc().toIso8601String(),
              },
            )
            .toList(),
        'deal_activities': snap.activities
            .map(
              (a) => {
                'id': a.id,
                'deal_id': a.dealId,
                'activity_type': a.activityType,
                'note': a.note,
                'created_at': a.createdAt.toUtc().toIso8601String(),
              },
            )
            .toList(),
        'deal_payments': snap.payments
            .map(
              (p) => {
                'id': p.id,
                'deal_id': p.dealId,
                'amount_paise': p.amountPaise,
                'payment_mode': p.paymentMode,
                'payment_date': p.paymentDate,
                'reference_note': p.referenceNote,
                'receipt_number': p.receiptNumber,
                'created_at': p.createdAt.toUtc().toIso8601String(),
              },
            )
            .toList(),
      },
    };
  }

  static Future<int> restoreJsonSnapshot({
    required String rawJson,
    required AppDatabase db,
    required String workspaceId,
  }) async {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic> ||
        decoded['format'] != snapshotFormat ||
        decoded['records'] is! Map) {
      throw const FormatException(
        'Choose a valid CRM TOOL JSON backup snapshot.',
      );
    }

    final records = Map<String, dynamic>.from(decoded['records'] as Map);
    final rawClients = List<Map<String, dynamic>>.from(
      (records['clients'] as List?) ?? const [],
    );
    final rawDeals = List<Map<String, dynamic>>.from(
      (records['deals'] as List?) ?? const [],
    );
    final rawActs = List<Map<String, dynamic>>.from(
      (records['deal_activities'] as List?) ?? const [],
    );
    final rawPays = List<Map<String, dynamic>>.from(
      (records['deal_payments'] as List?) ?? const [],
    );

    final clientIds = rawClients.map((e) => e['id'] as String).toSet();
    final dealIds = rawDeals.map((e) => e['id'] as String).toSet();
    for (final d in rawDeals) {
      if (!clientIds.contains(d['client_id'])) {
        throw const FormatException(
          'Snapshot references a missing client record.',
        );
      }
    }
    for (final a in rawActs) {
      if (!dealIds.contains(a['deal_id'])) {
        throw const FormatException(
          'Snapshot activity references a missing deal.',
        );
      }
    }
    for (final p in rawPays) {
      if (!dealIds.contains(p['deal_id'])) {
        throw const FormatException(
          'Snapshot payment references a missing deal.',
        );
      }
    }

    var inserted = 0;
    await db.transaction(() async {
      final existingClients =
          (await (db.select(
                db.clients,
              )..where((t) => t.workspaceId.equals(workspaceId))).get())
              .map((e) => e.id)
              .toSet();
      final existingDeals =
          (await (db.select(
                db.deals,
              )..where((t) => t.workspaceId.equals(workspaceId))).get())
              .map((e) => e.id)
              .toSet();
      final existingActs =
          (await (db.select(
                db.dealActivities,
              )..where((t) => t.workspaceId.equals(workspaceId))).get())
              .map((e) => e.id)
              .toSet();
      final existingPays =
          (await (db.select(
                db.dealPayments,
              )..where((t) => t.workspaceId.equals(workspaceId))).get())
              .map((e) => e.id)
              .toSet();

      for (final c in rawClients) {
        final id = c['id'] as String;
        if (existingClients.contains(id)) continue;
        await db
            .into(db.clients)
            .insert(
              ClientsCompanion.insert(
                id: id,
                workspaceId: workspaceId,
                name: c['name'] as String,
                phone: c['phone'] as String,
                locality: Value((c['locality'] as String?) ?? ''),
                companyName: Value((c['company_name'] as String?) ?? ''),
                gstin: Value((c['gstin'] as String?) ?? ''),
                isDeleted: Value((c['is_deleted'] as bool?) ?? false),
                deletedAt: Value(
                  c['deleted_at'] != null
                      ? DateTime.parse(c['deleted_at'] as String)
                      : null,
                ),
                createdAt: DateTime.parse(c['created_at'] as String),
                updatedAt: DateTime.parse(c['updated_at'] as String),
              ),
            );
        inserted++;
      }

      for (final d in rawDeals) {
        final id = d['id'] as String;
        if (existingDeals.contains(id)) continue;
        await db
            .into(db.deals)
            .insert(
              DealsCompanion.insert(
                id: id,
                workspaceId: workspaceId,
                clientId: d['client_id'] as String,
                workTitle: d['work_title'] as String,
                stage: Value(
                  DealStage.fromValue(d['stage'] as String?).dbValue,
                ),
                quotedAmountPaise: Value(
                  (d['quoted_amount_paise'] as num?)?.toInt() ?? 0,
                ),
                confirmedAmountPaise: Value(
                  (d['confirmed_amount_paise'] as num?)?.toInt() ?? 0,
                ),
                amountLocked: Value((d['amount_locked'] as bool?) ?? false),
                receivedAmountPaise: Value(
                  (d['received_amount_paise'] as num?)?.toInt() ?? 0,
                ),
                externalQuoteRef: Value(
                  (d['external_quote_ref'] as String?) ?? '',
                ),
                notes: Value((d['notes'] as String?) ?? ''),
                lostReason: Value((d['lost_reason'] as String?) ?? ''),
                nextFollowupDate: Value(d['next_followup_date'] as String?),
                reminderTime: Value(d['reminder_time'] as String?),
                isDeleted: Value((d['is_deleted'] as bool?) ?? false),
                deletedAt: Value(
                  d['deleted_at'] != null
                      ? DateTime.parse(d['deleted_at'] as String)
                      : null,
                ),
                createdAt: DateTime.parse(d['created_at'] as String),
                updatedAt: DateTime.parse(d['updated_at'] as String),
              ),
            );
        inserted++;
      }

      for (final a in rawActs) {
        final id = a['id'] as String;
        if (existingActs.contains(id)) continue;
        await db
            .into(db.dealActivities)
            .insert(
              DealActivitiesCompanion.insert(
                id: id,
                workspaceId: workspaceId,
                dealId: a['deal_id'] as String,
                activityType: a['activity_type'] as String,
                note: a['note'] as String,
                createdAt: DateTime.parse(a['created_at'] as String),
              ),
            );
        inserted++;
      }

      for (final pay in rawPays) {
        final id = pay['id'] as String;
        if (existingPays.contains(id)) continue;
        await db
            .into(db.dealPayments)
            .insert(
              DealPaymentsCompanion.insert(
                id: id,
                workspaceId: workspaceId,
                dealId: pay['deal_id'] as String,
                amountPaise: (pay['amount_paise'] as num).toInt(),
                paymentMode: pay['payment_mode'] as String,
                paymentDate: pay['payment_date'] as String,
                referenceNote: Value((pay['reference_note'] as String?) ?? ''),
                receiptNumber: pay['receipt_number'] as String,
                createdAt: DateTime.parse(pay['created_at'] as String),
              ),
            );
        inserted++;
      }
    });

    return inserted;
  }

  static Future<File?> shareTextFile({
    required String content,
    required String fileName,
    required String mimeType,
  }) async {
    final date = AppDateUtils.dateKey(DateTime.now());
    final cleanName = fileName.replaceAll('{date}', date);
    if (!kIsWeb && Platform.isWindows) {
      final bytes = Uint8List.fromList(utf8.encode(content));
      final savedUri = await FilePicker.saveFile(
        dialogTitle: 'Save $cleanName',
        fileName: cleanName,
        bytes: bytes,
        mimeType: mimeType,
      );
      if (savedUri == null) return null;
      final file = File(savedUri.toFilePath(windows: true));
      if (!await file.exists()) {
        await file.writeAsBytes(bytes, flush: true);
      }
      return file;
    }

    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, cleanName));
    await file.writeAsString(content, flush: true);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path, mimeType: mimeType)]),
    );
    return file;
  }
}
