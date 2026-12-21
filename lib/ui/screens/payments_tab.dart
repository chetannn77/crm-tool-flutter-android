import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/crm_models.dart';
import '../../domain/models/deal_stage.dart';
import '../../domain/utils/contact_utils.dart';
import '../../domain/utils/date_utils.dart';
import '../../domain/utils/money_format.dart';
import '../../services/pdf_statement_service.dart';
import '../../state/crm_controller.dart';
import '../sheets/deal_detail_sheet.dart';
import '../sheets/payment_sheet.dart';
import '../widgets/crm_widgets.dart';

class PaymentsTab extends StatefulWidget {
  const PaymentsTab({super.key, required this.controller});
  final CrmController controller;

  @override
  State<PaymentsTab> createState() => _PaymentsTabState();
}

class _PaymentsTabState extends State<PaymentsTab> {
  String _filter = 'pending';

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = context.palette;
    final clients = c.clientsById;
    final dealsById = {for (final d in c.activeDeals) d.id: d};

    final trackedDeals = c.activeDeals.where((d) {
      if (d.stage == DealStage.lost) return false;
      return d.stage == DealStage.confirmedWorking ||
          d.stage == DealStage.completed ||
          d.effectiveAmountPaise > 0 ||
          d.receivedAmountPaise > 0;
    }).toList()..sort((a, b) => b.pendingPaise.compareTo(a.pendingPaise));

    final confirmedTotal = trackedDeals.fold<int>(
      0,
      (s, d) => s + d.effectiveAmountPaise,
    );
    final receivedTotal = trackedDeals.fold<int>(
      0,
      (s, d) => s + d.receivedAmountPaise,
    );
    final pendingTotal = trackedDeals.fold<int>(
      0,
      (s, d) => s + d.pendingPaise,
    );

    final allPayments =
        (c.snapshot?.payments ?? const <DealPaymentModel>[])
            .where((pay) => dealsById.containsKey(pay.dealId))
            .toList()
          ..sort((a, b) => b.paymentDate.compareTo(a.paymentDate));

    final modeTotals = <String, int>{'UPI': 0, 'Bank Transfer': 0, 'Cash': 0};
    for (final pay in allPayments) {
      modeTotals[pay.paymentMode] =
          (modeTotals[pay.paymentMode] ?? 0) + pay.amountPaise;
    }

    final filteredDeals = trackedDeals.where((d) {
      if (_filter == 'pending') return d.pendingPaise > 0;
      if (_filter == 'settled') return d.pendingPaise == 0;
      return true;
    }).toList();

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 96),
          sliver: SliverList.list(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _PayMetric(
                              label: 'Confirmed Value',
                              value: MoneyFormat.formatInr(confirmedTotal),
                            ),
                          ),
                          Expanded(
                            child: _PayMetric(
                              label: 'Total Received',
                              value: MoneyFormat.formatInr(receivedTotal),
                              color: p.success,
                            ),
                          ),
                          Expanded(
                            child: _PayMetric(
                              label: 'Pending Due',
                              value: MoneyFormat.formatInr(pendingTotal),
                              color: pendingTotal > 0 ? p.warn : p.success,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'UPI ${MoneyFormat.formatInr(modeTotals['UPI'] ?? 0)} · '
                        'Bank ${MoneyFormat.formatInr(modeTotals['Bank Transfer'] ?? 0)} · '
                        'Cash ${MoneyFormat.formatInr(modeTotals['Cash'] ?? 0)}',
                        style: AppTheme.monoStyle(size: 11.5, color: p.muted),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    ChoiceChip(
                      label: Text(
                        'Pending (${trackedDeals.where((d) => d.pendingPaise > 0).length})',
                      ),
                      selected: _filter == 'pending',
                      onSelected: (_) => setState(() => _filter = 'pending'),
                    ),
                    const SizedBox(width: 6),
                    ChoiceChip(
                      label: Text('All Deals (${trackedDeals.length})'),
                      selected: _filter == 'all',
                      onSelected: (_) => setState(() => _filter = 'all'),
                    ),
                    const SizedBox(width: 6),
                    ChoiceChip(
                      label: Text(
                        'Settled (${trackedDeals.where((d) => d.pendingPaise == 0).length})',
                      ),
                      selected: _filter == 'settled',
                      onSelected: (_) => setState(() => _filter = 'settled'),
                    ),
                    const SizedBox(width: 6),
                    ChoiceChip(
                      label: Text('Receipts (${allPayments.length})'),
                      selected: _filter == 'receipts',
                      onSelected: (_) => setState(() => _filter = 'receipts'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (_filter == 'receipts') ...[
                if (allPayments.isEmpty)
                  const EmptyStateCard(
                    icon: Icons.receipt_long_outlined,
                    title: 'No receipts recorded yet',
                  )
                else
                  for (final pay in allPayments) ...[
                    Card(
                      child: ListTile(
                        title: Text(
                          '${MoneyFormat.formatInr(pay.amountPaise)} · ${pay.paymentMode}',
                          style: AppTheme.monoStyle(
                            size: 14,
                            weight: FontWeight.w800,
                          ),
                        ),
                        subtitle: Text(
                          '${dealsById[pay.dealId]?.workTitle ?? ''} · '
                          '${clients[dealsById[pay.dealId]?.clientId]?.name ?? ''}\n'
                          '${AppDateUtils.formatDate(pay.paymentDate)} · ${pay.receiptNumber}',
                        ),
                        isThreeLine: true,
                        trailing: IconButton(
                          icon: const Icon(Icons.picture_as_pdf_outlined),
                          onPressed: () async {
                            final deal = dealsById[pay.dealId]!;
                            final bytes =
                                await PdfStatementService.buildReceiptBytes(
                                  profile: c.profile,
                                  payment: pay,
                                  deal: deal,
                                  client: clients[deal.clientId],
                                );
                            final saved = await PdfStatementService.sharePdf(
                              bytes: bytes,
                              fileName: '${pay.receiptNumber}.pdf',
                              subject: 'Payment Receipt ${pay.receiptNumber}',
                            );
                            if (saved != null && context.mounted) {
                              showSavedFileSnackBar(
                                context,
                                saved,
                                'Receipt PDF',
                              );
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
              ] else if (filteredDeals.isEmpty)
                EmptyStateCard(
                  icon: Icons.account_balance_wallet_outlined,
                  title: _filter == 'pending'
                      ? 'No pending client balances'
                      : 'No deals in this payment filter',
                )
              else if (MediaQuery.sizeOf(context).width >= 1000)
                LayoutBuilder(
                  builder: (context, constraints) {
                    const gap = 12.0;
                    final cardWidth = (constraints.maxWidth - gap) / 2;
                    return Wrap(
                      spacing: gap,
                      runSpacing: 10,
                      children: [
                        for (final deal in filteredDeals)
                          SizedBox(
                            width: cardWidth,
                            child: Card(
                              child: InkWell(
                                onTap: () => showCrmSheet(
                                  context: context,
                                  builder: (_) => DealDetailSheet(
                                    controller: c,
                                    dealId: deal.id,
                                  ),
                                ),
                                borderRadius: BorderRadius.circular(14),
                                child: Padding(
                                  padding: const EdgeInsets.all(15),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          StagePill(stage: deal.stage),
                                          Text(
                                            deal.pendingPaise == 0
                                                ? 'Settled'
                                                : 'Balance Due',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: deal.pendingPaise == 0
                                                  ? p.success
                                                  : p.warn,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        deal.workTitle,
                                        style: const TextStyle(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        '${clients[deal.clientId]?.name ?? 'Client'} · ${clients[deal.clientId]?.phone ?? ''}',
                                        style: TextStyle(
                                          color: p.muted,
                                          fontSize: 13,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: _PayMetric(
                                              label: 'Confirmed',
                                              value: MoneyFormat.formatInr(
                                                deal.effectiveAmountPaise,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: _PayMetric(
                                              label: 'Received',
                                              value: MoneyFormat.formatInr(
                                                deal.receivedAmountPaise,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: _PayMetric(
                                              label: 'Pending',
                                              value: MoneyFormat.formatInr(
                                                deal.pendingPaise,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Wrap(
                                        spacing: 8,
                                        children: [
                                          FilledButton.icon(
                                            onPressed: () => showCrmSheet(
                                              context: context,
                                              builder: (_) =>
                                                  RecordPaymentSheet(
                                                    controller: c,
                                                    deal: deal,
                                                  ),
                                            ),
                                            icon: const Icon(
                                              Icons.add,
                                              size: 17,
                                            ),
                                            label: const Text('Record Payment'),
                                          ),
                                          if (deal.pendingPaise > 0 &&
                                              clients[deal.clientId] != null)
                                            OutlinedButton.icon(
                                              onPressed: () => launchExternalSafely(
                                                context,
                                                ContactUtils.buildWhatsAppUri(
                                                  phone: clients[deal.clientId]!
                                                      .phone,
                                                  message:
                                                      ContactUtils.stageWhatsAppMessage(
                                                        client:
                                                            clients[deal
                                                                .clientId]!,
                                                        deal: deal,
                                                        companyName: c
                                                            .profile
                                                            .displayName,
                                                      ),
                                                ),
                                              ),
                                              icon: Icon(
                                                Icons.chat_bubble_outline,
                                                size: 16,
                                                color: p.success,
                                              ),
                                              label: Text(
                                                'Remind',
                                                style: TextStyle(
                                                  color: p.success,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                )
              else
                for (final deal in filteredDeals)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: InkWell(
                        onTap: () => showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          builder: (_) =>
                              DealDetailSheet(controller: c, dealId: deal.id),
                        ),
                        borderRadius: BorderRadius.circular(14),
                        child: Padding(
                          padding: const EdgeInsets.all(15),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  StagePill(stage: deal.stage),
                                  Text(
                                    deal.pendingPaise == 0
                                        ? 'Settled'
                                        : 'Balance Due',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: deal.pendingPaise == 0
                                          ? p.success
                                          : p.warn,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                deal.workTitle,
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${clients[deal.clientId]?.name ?? 'Client'} · ${clients[deal.clientId]?.phone ?? ''}',
                                style: TextStyle(color: p.muted, fontSize: 13),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: _PayMetric(
                                      label: 'Confirmed',
                                      value: MoneyFormat.formatInr(
                                        deal.effectiveAmountPaise,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: _PayMetric(
                                      label: 'Received',
                                      value: MoneyFormat.formatInr(
                                        deal.receivedAmountPaise,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: _PayMetric(
                                      label: 'Pending',
                                      value: MoneyFormat.formatInr(
                                        deal.pendingPaise,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                children: [
                                  FilledButton.icon(
                                    onPressed: () => showModalBottomSheet(
                                      context: context,
                                      isScrollControlled: true,
                                      builder: (_) => RecordPaymentSheet(
                                        controller: c,
                                        deal: deal,
                                      ),
                                    ),
                                    icon: const Icon(Icons.add, size: 17),
                                    label: const Text('Record Payment'),
                                  ),
                                  if (deal.pendingPaise > 0 &&
                                      clients[deal.clientId] != null)
                                    OutlinedButton.icon(
                                      onPressed: () => launchExternalSafely(
                                        context,
                                        ContactUtils.buildWhatsAppUri(
                                          phone: clients[deal.clientId]!.phone,
                                          message:
                                              ContactUtils.stageWhatsAppMessage(
                                                client: clients[deal.clientId]!,
                                                deal: deal,
                                                companyName:
                                                    c.profile.displayName,
                                              ),
                                        ),
                                      ),
                                      icon: Icon(
                                        Icons.chat_bubble_outline,
                                        size: 16,
                                        color: p.success,
                                      ),
                                      label: Text(
                                        'Remind',
                                        style: TextStyle(color: p.success),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PayMetric extends StatelessWidget {
  const _PayMetric({required this.label, required this.value, this.color});
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: p.muted)),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTheme.monoStyle(
            size: 13.5,
            weight: FontWeight.w800,
            color: color ?? p.text,
          ),
        ),
      ],
    );
  }
}
