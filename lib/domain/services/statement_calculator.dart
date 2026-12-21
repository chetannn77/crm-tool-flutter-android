import 'dart:math' as math;
import '../models/crm_models.dart';
import '../models/deal_stage.dart';
import '../utils/date_utils.dart';

class StatementRow {
  const StatementRow({
    required this.clientName,
    required this.workTitle,
    required this.stageLabel,
    required this.modesSummary,
    required this.billedPaise,
    required this.receivedPaise,
    required this.balancePaise,
  });

  final String clientName;
  final String workTitle;
  final String stageLabel;
  final String modesSummary;
  final int billedPaise;
  final int receivedPaise;
  final int balancePaise;
}

class StatementReport {
  const StatementReport({
    required this.openingBalancePaise,
    required this.billedPaise,
    required this.receivedPaise,
    required this.closingBalancePaise,
    required this.overpaidPaise,
    required this.activeCount,
    required this.completedCount,
    required this.modeTotalsPaise,
    required this.rows,
  });

  final int openingBalancePaise;
  final int billedPaise;
  final int receivedPaise;
  final int closingBalancePaise;
  final int overpaidPaise;
  final int activeCount;
  final int completedCount;
  final Map<String, int> modeTotalsPaise;
  final List<StatementRow> rows;
}

class StatementCalculator {
  StatementCalculator._();

  static StatementReport compute({
    required List<ClientModel> clients,
    required List<DealModel> deals,
    required List<DealPaymentModel> payments,
    String periodStart = '',
    String periodEnd = '',
  }) {
    final deletedClients = {
      for (final c in clients)
        if (c.isDeleted) c.id,
    };
    final clientsById = {for (final c in clients) c.id: c};
    final paymentsByDeal = <String, List<DealPaymentModel>>{};

    for (final p in payments) {
      paymentsByDeal.putIfAbsent(p.dealId, () => []).add(p);
    }

    final hasPeriod = periodStart.isNotEmpty || periodEnd.isNotEmpty;
    bool beforeStart(String day) =>
        periodStart.isNotEmpty && day.compareTo(periodStart) < 0;
    bool inPeriod(String day) =>
        (periodStart.isEmpty || day.compareTo(periodStart) >= 0) &&
        (periodEnd.isEmpty || day.compareTo(periodEnd) <= 0);

    var openingBilled = 0;
    var openingReceived = 0;
    var billed = 0;
    var received = 0;
    var allTimePending = 0;
    var allTimeOverpaid = 0;
    var activeCount = 0;
    var completedCount = 0;
    final modeTotals = <String, int>{'UPI': 0, 'Bank Transfer': 0, 'Cash': 0};
    final rows = <StatementRow>[];

    final sortedDeals =
        deals
            .where((d) => !d.isDeleted && !deletedClients.contains(d.clientId))
            .toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    for (final deal in sortedDeals) {
      if (deal.stage == DealStage.lost) continue;
      if (deal.stage == DealStage.completed) {
        completedCount++;
      } else {
        activeCount++;
      }

      final client = clientsById[deal.clientId];
      final dealDate = AppDateUtils.dateKey(deal.createdAt);
      final dealBilled = deal.effectiveAmountPaise;
      final dealPaid = deal.receivedAmountPaise;
      final dealPending = deal.pendingPaise;
      allTimePending += dealPending;
      allTimeOverpaid += deal.overpaidPaise;

      final installments = paymentsByDeal[deal.id] ?? const [];
      final installmentSum = installments.fold<int>(
        0,
        (s, p) => s + p.amountPaise,
      );
      final unledgeredAdvance = math.max(0, dealPaid - installmentSum);

      if (!hasPeriod) {
        billed += dealBilled;
        received += dealPaid;
        final modes = <String>{};
        for (final entry in installments) {
          modes.add(entry.paymentMode);
          modeTotals[entry.paymentMode] =
              (modeTotals[entry.paymentMode] ?? 0) + entry.amountPaise;
        }
        rows.add(
          StatementRow(
            clientName: client?.name ?? 'Client',
            workTitle: deal.workTitle,
            stageLabel: deal.stage.label,
            modesSummary: modes.isNotEmpty
                ? modes.join(', ')
                : (dealPaid > 0 ? 'Direct' : '—'),
            billedPaise: dealBilled,
            receivedPaise: dealPaid,
            balancePaise: dealPending,
          ),
        );
        continue;
      }

      if (beforeStart(dealDate)) {
        openingBilled += dealBilled;
        openingReceived += unledgeredAdvance;
      } else if (inPeriod(dealDate)) {
        billed += dealBilled;
        received += unledgeredAdvance;
      }

      var rowPeriodReceived = inPeriod(dealDate) ? unledgeredAdvance : 0;
      final rowModes = <String>{};
      for (final entry in installments) {
        final pDate = entry.paymentDate;
        if (beforeStart(pDate)) {
          openingReceived += entry.amountPaise;
        } else if (inPeriod(pDate)) {
          received += entry.amountPaise;
          rowPeriodReceived += entry.amountPaise;
          rowModes.add(entry.paymentMode);
          modeTotals[entry.paymentMode] =
              (modeTotals[entry.paymentMode] ?? 0) + entry.amountPaise;
        }
      }

      final rowBilled = inPeriod(dealDate) ? dealBilled : 0;
      if (inPeriod(dealDate) || rowPeriodReceived > 0) {
        rows.add(
          StatementRow(
            clientName: client?.name ?? 'Client',
            workTitle: deal.workTitle,
            stageLabel: deal.stage.label,
            modesSummary: rowModes.isNotEmpty
                ? rowModes.join(', ')
                : (rowPeriodReceived > 0 ? 'Direct' : '—'),
            billedPaise: rowBilled,
            receivedPaise: rowPeriodReceived,
            balancePaise: dealPending,
          ),
        );
      }
    }

    final openingBalance = hasPeriod ? openingBilled - openingReceived : 0;
    final closingBalance = hasPeriod
        ? openingBalance + billed - received
        : allTimePending;

    return StatementReport(
      openingBalancePaise: openingBalance,
      billedPaise: billed,
      receivedPaise: received,
      closingBalancePaise: closingBalance,
      overpaidPaise: allTimeOverpaid,
      activeCount: activeCount,
      completedCount: completedCount,
      modeTotalsPaise: modeTotals,
      rows: rows,
    );
  }
}
