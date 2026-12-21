import 'package:crm_tool/domain/models/crm_models.dart';
import 'package:crm_tool/domain/models/deal_stage.dart';
import 'package:crm_tool/domain/services/reminder_engine.dart';
import 'package:crm_tool/domain/services/statement_calculator.dart';
import 'package:crm_tool/domain/utils/contact_utils.dart';
import 'package:crm_tool/domain/utils/date_utils.dart';
import 'package:crm_tool/domain/utils/money_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MoneyFormat & Settlement Validation', () {
    test(
      'parses INR currency accurately to paise and formats Indian commas',
      () {
        expect(MoneyFormat.parseAmountToPaise('125000'), 12500000);
        expect(MoneyFormat.parseAmountToPaise('1,25,000.50'), 12500050);
        expect(MoneyFormat.formatInr(12500000), '₹1,25,000');
        expect(MoneyFormat.formatInr(12500050), '₹1,25,000.50');
        expect(
          () => MoneyFormat.parseAmountToPaise('-100'),
          throwsFormatException,
        );
        expect(
          () => MoneyFormat.parseAmountToPaise('0', allowZero: false),
          throwsFormatException,
        );
      },
    );

    test('blocks marking Completed when pending balance remains', () {
      expect(
        () => MoneyFormat.validateSettlement(
          targetStage: DealStage.completed,
          effectiveAmountPaise: 5000000,
          receivedAmountPaise: 3000000,
        ),
        throwsFormatException,
      );

      expect(
        () => MoneyFormat.validateSettlement(
          targetStage: DealStage.completed,
          effectiveAmountPaise: 5000000,
          receivedAmountPaise: 5000000,
        ),
        returnsNormally,
      );
    });
  });

  group('ContactUtils & Phone Normalization', () {
    test('normalizes Indian mobile formats and blocks unsafe URLs', () {
      expect(ContactUtils.normalizePhone('98765 43210'), '+919876543210');
      expect(ContactUtils.normalizePhone('09876543210'), '+919876543210');
      expect(ContactUtils.normalizePhone('919876543210'), '+919876543210');
      expect(ContactUtils.normalizePhone('abc123'), '');

      final callUri = ContactUtils.buildCallUri('9876543210');
      expect(callUri?.toString(), 'tel:+919876543210');

      final waUri = ContactUtils.buildWhatsAppUri(
        phone: '9876543210',
        message: 'Hello client',
      );
      expect(waUri?.scheme, 'https');
      expect(waUri?.host, 'wa.me');

      expect(ContactUtils.secureHttpsUrl('javascript:alert(1)'), isNull);
      expect(ContactUtils.secureHttpsUrl('http://example.com'), isNull);
      expect(
        ContactUtils.secureHttpsUrl('https://play.google.com/store/apps'),
        isNotNull,
      );
    });
  });

  group('ReminderEngine 3x Daily & Auto-Clear Lifecycle', () {
    final now = DateTime(2026, 6, 15, 10, 30);
    final client = ClientModel(
      id: 'c1',
      workspaceId: 'w1',
      name: 'Aarav Patel',
      phone: '+919876543210',
      createdAt: now,
      updatedAt: now,
    );

    test(
      'computes pending digest, exact-time trigger, 3x daily slots, and clears on Done',
      () {
        final dOverdue = DealModel(
          id: 'd1',
          workspaceId: 'w1',
          clientId: 'c1',
          workTitle: 'Modular Kitchen',
          stage: DealStage.quotationSent,
          quotedAmountPaise: 15000000,
          nextFollowupDate: '2026-06-14',
          createdAt: now,
          updatedAt: now,
        );
        final dExactToday = DealModel(
          id: 'd2',
          workspaceId: 'w1',
          clientId: 'c1',
          workTitle: 'Wardrobe Design',
          stage: DealStage.siteVisitedRfq,
          nextFollowupDate: '2026-06-15',
          reminderTime: '09:45',
          createdAt: now,
          updatedAt: now,
        );
        final dNewInquiry = DealModel(
          id: 'd3',
          workspaceId: 'w1',
          clientId: 'c1',
          workTitle: 'Office Cabin',
          stage: DealStage.newInquiry,
          createdAt: now,
          updatedAt: now,
        );

        final digest = ReminderEngine.computeDigest(
          deals: [dOverdue, dExactToday, dNewInquiry],
          clientsById: {'c1': client},
          activities: const [],
          now: now,
        );

        expect(digest.overdue, 1);
        expect(digest.dueToday, 1);
        expect(digest.pendingInquiries, 1);
        expect(digest.urgentItems.map((i) => i.deal.id).toList(), [
          'd1',
          'd2',
          'd3',
        ]);

        // Planned schedule at 10:30 AM should skip past 09:00 Morning slot today and schedule Afternoon + Evening + next days.
        final planned = ReminderEngine.buildPlannedSchedule(
          deals: [dNewInquiry],
          clientsById: {'c1': client},
          activities: const [],
          schedule: const ReminderSchedule(),
          now: now,
          companyName: 'Apex Interiors',
          slotDays: 2,
        );
        final todayTags = planned
            .where((p) => p.tag.startsWith('slot:2026-06-15:'))
            .map((p) => p.tag)
            .toList();
        expect(todayTags, [
          'slot:2026-06-15:afternoon',
          'slot:2026-06-15:evening',
        ]);
        expect(planned.first.title, contains('Apex Interiors'));

        // Once Marked Done today with no nextFollowupDate, auto-clear removes today's digest item & slot triggers.
        final doneDeal = dNewInquiry.copyWith(clearFollowupDate: true);
        final doneAct = DealActivityModel(
          id: 'a1',
          workspaceId: 'w1',
          dealId: 'd3',
          activityType: 'Follow-up completed',
          note: 'Follow-up marked done.',
          createdAt: now.add(const Duration(minutes: 5)),
        );
        final clearedDigest = ReminderEngine.computeDigest(
          deals: [doneDeal],
          clientsById: {'c1': client},
          activities: [doneAct],
          now: now,
          localCleared: {'d3': AppDateUtils.dateKey(now)},
        );
        expect(clearedDigest.urgentItems, isEmpty);
      },
    );
  });

  group('StatementCalculator Opening / Billed / Received / Closing Balance', () {
    test(
      'tracks period opening, period receipts, mode breakdown, and excludes Lost/Deleted',
      () {
        final client = ClientModel(
          id: 'c1',
          workspaceId: 'w1',
          name: 'Mehta Infra',
          phone: '+919999988888',
          createdAt: DateTime(2026, 4, 10),
          updatedAt: DateTime(2026, 4, 10),
        );
        final dealPrior = DealModel(
          id: 'd-apr',
          workspaceId: 'w1',
          clientId: 'c1',
          workTitle: 'Lobby False Ceiling',
          stage: DealStage.confirmedWorking,
          confirmedAmountPaise: 10000000, // 1,00,000
          receivedAmountPaise: 6000000, // 40,000 in Apr + 20,000 in May
          createdAt: DateTime(2026, 4, 15),
          updatedAt: DateTime(2026, 5, 5),
        );
        final dealCurrent = DealModel(
          id: 'd-may',
          workspaceId: 'w1',
          clientId: 'c1',
          workTitle: 'Reception Panelling',
          stage: DealStage.confirmedWorking,
          confirmedAmountPaise: 5000000, // 50,000
          receivedAmountPaise: 1500000, // 15,000 in May
          createdAt: DateTime(2026, 5, 10),
          updatedAt: DateTime(2026, 5, 12),
        );
        final dealLost = DealModel(
          id: 'd-lost',
          workspaceId: 'w1',
          clientId: 'c1',
          workTitle: 'Skipped Tender',
          stage: DealStage.lost,
          quotedAmountPaise: 9000000,
          lostReason: 'Price',
          createdAt: DateTime(2026, 5, 11),
          updatedAt: DateTime(2026, 5, 11),
        );

        final payments = [
          DealPaymentModel(
            id: 'p1',
            workspaceId: 'w1',
            dealId: 'd-apr',
            amountPaise: 4000000,
            paymentMode: 'Bank Transfer',
            paymentDate: '2026-04-20',
            receiptNumber: 'RCP-01',
            createdAt: DateTime(2026, 4, 20),
          ),
          DealPaymentModel(
            id: 'p2',
            workspaceId: 'w1',
            dealId: 'd-apr',
            amountPaise: 2000000,
            paymentMode: 'UPI',
            paymentDate: '2026-05-05',
            receiptNumber: 'RCP-02',
            createdAt: DateTime(2026, 5, 5),
          ),
          DealPaymentModel(
            id: 'p3',
            workspaceId: 'w1',
            dealId: 'd-may',
            amountPaise: 1500000,
            paymentMode: 'Cash',
            paymentDate: '2026-05-12',
            receiptNumber: 'RCP-03',
            createdAt: DateTime(2026, 5, 12),
          ),
        ];

        final report = StatementCalculator.compute(
          clients: [client],
          deals: [dealPrior, dealCurrent, dealLost],
          payments: payments,
          periodStart: '2026-05-01',
          periodEnd: '2026-05-31',
        );

        expect(report.openingBalancePaise, 6000000); // 1,00,000 - 40,000
        expect(report.billedPaise, 5000000);
        expect(report.receivedPaise, 3500000); // 20,000 + 15,000
        expect(report.closingBalancePaise, 7500000); // 60,000 + 50,000 - 35,000
        expect(report.modeTotalsPaise['UPI'], 2000000);
        expect(report.modeTotalsPaise['Cash'], 1500000);
        expect(report.rows.length, 2);
      },
    );
  });
}
