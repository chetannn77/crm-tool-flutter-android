import '../models/crm_models.dart';
import '../models/deal_stage.dart';
import '../utils/date_utils.dart';

class ReminderItem {
  const ReminderItem({
    required this.deal,
    required this.client,
    required this.kind,
    required this.urgency,
    required this.dateKey,
    required this.time,
    required this.reasonLabel,
  });

  final DealModel deal;
  final ClientModel? client;
  final String kind; // overdue, exact, due_today, new_inquiry
  final int urgency;
  final String dateKey;
  final String? time;
  final String reasonLabel;
}

class PlannedNotification {
  const PlannedNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.scheduledAt,
    required this.payload,
    required this.tag,
  });

  final int id;
  final String title;
  final String body;
  final DateTime scheduledAt;
  final String payload;
  final String tag;
}

class ReminderDigest {
  const ReminderDigest({
    required this.today,
    required this.nowTime,
    required this.pendingInquiries,
    required this.dueToday,
    required this.overdue,
    required this.urgentItems,
    required this.stageCounts,
  });

  final String today;
  final String nowTime;
  final int pendingInquiries;
  final int dueToday;
  final int overdue;
  final List<ReminderItem> urgentItems;
  final Map<DealStage, int> stageCounts;
}

class ReminderEngine {
  ReminderEngine._();

  static int notificationIdForTag(String tag) {
    var hash = 0x811c9dc5;
    for (var i = 0; i < tag.length; i++) {
      hash ^= tag.codeUnitAt(i);
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return (hash % 1900000000) + 1000;
  }

  static int dealNotificationId(String dealId) =>
      notificationIdForTag('deal:$dealId');

  static bool isDealClearedToday({
    required DealModel deal,
    required List<DealActivityModel> activities,
    required String today,
    Map<String, String> localCleared = const {},
  }) {
    if (localCleared[deal.id] == today) return true;
    final todayActs =
        activities
            .where(
              (a) =>
                  a.dealId == deal.id &&
                  AppDateUtils.dateKey(a.createdAt) == today &&
                  (a.activityType == 'Follow-up completed' ||
                      a.activityType == 'Follow-up reopened' ||
                      a.activityType == 'Reminder time'),
            )
            .toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    if (todayActs.isEmpty) return false;
    final latest = todayActs.last;
    return latest.activityType == 'Follow-up completed' &&
        deal.nextFollowupDate == null;
  }

  static ReminderDigest computeDigest({
    required List<DealModel> deals,
    required Map<String, ClientModel> clientsById,
    required List<DealActivityModel> activities,
    required DateTime now,
    Map<String, String> localCleared = const {},
  }) {
    final today = AppDateUtils.dateKey(now);
    final nowTime = AppDateUtils.timeKey(now);
    final nowMins = AppDateUtils.parseTimeMinutes(nowTime) ?? 0;

    var pendingInquiries = 0;
    var dueToday = 0;
    var overdue = 0;
    final items = <ReminderItem>[];
    final stageCounts = <DealStage, int>{
      DealStage.newInquiry: 0,
      DealStage.siteVisitedRfq: 0,
      DealStage.quotationSent: 0,
      DealStage.confirmedWorking: 0,
    };

    for (final deal in deals) {
      if (deal.isDeleted || deal.stage == DealStage.lost) continue;
      final client = clientsById[deal.clientId];
      if (client != null && client.isDeleted) continue;

      if (deal.stage == DealStage.newInquiry) pendingInquiries++;

      final fDate = deal.nextFollowupDate;
      if (fDate != null) {
        if (fDate.compareTo(today) < 0) {
          overdue++;
        } else if (fDate == today) {
          dueToday++;
        }
      }

      if (deal.stage == DealStage.completed) continue;

      final clearedToday = isDealClearedToday(
        deal: deal,
        activities: activities,
        today: today,
        localCleared: localCleared,
      );
      final rTime = AppDateUtils.isValidTime(deal.reminderTime)
          ? deal.reminderTime!
          : null;
      final rMins = AppDateUtils.parseTimeMinutes(rTime);

      String? kind;
      var urgency = 99;
      var reason = '';

      if (fDate != null && fDate.compareTo(today) < 0) {
        kind = 'overdue';
        urgency = 0;
        reason =
            'Overdue · ${AppDateUtils.formatDate(fDate)}'
            '${rTime != null ? ' ${AppDateUtils.formatTime12(rTime)}' : ''}';
      } else if (fDate == today &&
          rMins != null &&
          rMins <= nowMins &&
          !clearedToday) {
        kind = 'exact';
        urgency = 1;
        reason = 'Scheduled ${AppDateUtils.formatTime12(rTime)}';
      } else if (fDate == today && !clearedToday) {
        kind = 'due_today';
        urgency = 2;
        reason = rTime != null
            ? 'Today · ${AppDateUtils.formatTime12(rTime)}'
            : 'Due today';
      } else if (deal.stage == DealStage.newInquiry &&
          (fDate == null || fDate.compareTo(today) <= 0) &&
          !clearedToday) {
        kind = 'new_inquiry';
        urgency = 3;
        reason = 'New Inquiry · Needs follow-up';
      }

      if (kind != null) {
        if (stageCounts.containsKey(deal.stage)) {
          stageCounts[deal.stage] = stageCounts[deal.stage]! + 1;
        }
        items.add(
          ReminderItem(
            deal: deal,
            client: client,
            kind: kind,
            urgency: urgency,
            dateKey: fDate ?? today,
            time: rTime,
            reasonLabel: reason,
          ),
        );
      }
    }

    items.sort((a, b) {
      final u = a.urgency.compareTo(b.urgency);
      if (u != 0) return u;
      final d = a.dateKey.compareTo(b.dateKey);
      if (d != 0) return d;
      return (a.time ?? '99:99').compareTo(b.time ?? '99:99');
    });

    return ReminderDigest(
      today: today,
      nowTime: nowTime,
      pendingInquiries: pendingInquiries,
      dueToday: dueToday,
      overdue: overdue,
      urgentItems: items,
      stageCounts: stageCounts,
    );
  }

  static ({String title, String body, String tag})? buildSlotSummary({
    required ReminderDigest digest,
    required String slotLabel,
    required String slotKey,
    required String companyName,
  }) {
    final count = digest.urgentItems.length;
    if (count == 0) return null;

    final parts = <String>[];
    if ((digest.stageCounts[DealStage.newInquiry] ?? 0) > 0) {
      parts.add('${digest.stageCounts[DealStage.newInquiry]} New Inquiry');
    }
    if ((digest.stageCounts[DealStage.siteVisitedRfq] ?? 0) > 0) {
      parts.add(
        '${digest.stageCounts[DealStage.siteVisitedRfq]} Site Visited & RFQ',
      );
    }
    if ((digest.stageCounts[DealStage.quotationSent] ?? 0) > 0) {
      parts.add(
        '${digest.stageCounts[DealStage.quotationSent]} Quotation Sent',
      );
    }
    if ((digest.stageCounts[DealStage.confirmedWorking] ?? 0) > 0) {
      parts.add('${digest.stageCounts[DealStage.confirmedWorking]} Working');
    }

    final prefix = companyName.trim().isEmpty ? 'CRM TOOL' : companyName.trim();
    final lead = count == 1 ? '1 client follow-up' : '$count client follow-ups';
    final detail = parts.isNotEmpty ? ' (${parts.join(', ')})' : '';
    final overdueNote = digest.overdue > 0
        ? ' · ${digest.overdue} overdue'
        : '';

    return (
      title: '$prefix · $slotLabel Follow-Up',
      body: '$lead$detail$overdueNote.',
      tag: 'slot:${digest.today}:$slotKey',
    );
  }

  static List<PlannedNotification> buildPlannedSchedule({
    required List<DealModel> deals,
    required Map<String, ClientModel> clientsById,
    required List<DealActivityModel> activities,
    required ReminderSchedule schedule,
    required DateTime now,
    required String companyName,
    Map<String, String> localCleared = const {},
    int slotDays = 14,
  }) {
    if (!schedule.enabled) return const [];

    final planned = <PlannedNotification>[];
    final today = AppDateUtils.dateKey(now);
    final prefix = companyName.trim().isEmpty ? 'CRM TOOL' : companyName.trim();

    final slots = [
      (
        key: 'morning',
        label: 'Morning',
        time: schedule.morningTime,
        enabled: schedule.morningEnabled,
      ),
      (
        key: 'afternoon',
        label: 'Afternoon',
        time: schedule.afternoonTime,
        enabled: schedule.afternoonEnabled,
      ),
      (
        key: 'evening',
        label: 'Evening',
        time: schedule.eveningTime,
        enabled: schedule.eveningEnabled,
      ),
    ];

    for (var offset = 0; offset < slotDays; offset++) {
      final dateKey = AppDateUtils.addDaysKey(today, offset);
      final baseDay = DateTime.parse('${dateKey}T00:05:00');
      final digest = computeDigest(
        deals: deals,
        clientsById: clientsById,
        activities: activities,
        now: offset == 0 ? now : baseDay,
        localCleared: offset == 0 ? localCleared : const {},
      );
      if (digest.urgentItems.isEmpty) continue;

      for (final slot in slots) {
        if (!slot.enabled || !AppDateUtils.isValidTime(slot.time)) continue;
        final parts = slot.time.split(':');
        final scheduledAt = DateTime(
          baseDay.year,
          baseDay.month,
          baseDay.day,
          int.parse(parts[0]),
          int.parse(parts[1]),
        );
        if (!scheduledAt.isAfter(now)) continue;

        final summary = buildSlotSummary(
          digest: digest,
          slotLabel: slot.label,
          slotKey: slot.key,
          companyName: prefix,
        );
        if (summary == null) continue;

        planned.add(
          PlannedNotification(
            id: notificationIdForTag(summary.tag),
            title: summary.title,
            body: summary.body,
            scheduledAt: scheduledAt,
            payload: 'dashboard',
            tag: summary.tag,
          ),
        );
      }
    }

    final horizon = now.add(const Duration(days: 30));
    for (final deal in deals) {
      if (deal.isDeleted || deal.stage.isClosed) continue;
      final client = clientsById[deal.clientId];
      if (client != null && client.isDeleted) continue;

      final fDate = deal.nextFollowupDate;
      final rTime = deal.reminderTime;
      if (fDate == null || !AppDateUtils.isValidTime(rTime)) continue;

      final d = DateTime.tryParse('${fDate}T$rTime:00');
      if (d == null || !d.isAfter(now) || d.isAfter(horizon)) continue;

      final clientName = client?.name ?? 'Client';
      planned.add(
        PlannedNotification(
          id: dealNotificationId(deal.id),
          title: '$prefix · Client Reminder',
          body:
              '$clientName — ${deal.workTitle} (${AppDateUtils.formatTime12(rTime)})',
          scheduledAt: d,
          payload: 'deal:${deal.id}',
          tag: 'deal:${deal.id}',
        ),
      );
    }

    return planned;
  }
}
