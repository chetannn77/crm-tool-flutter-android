import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/crm_models.dart';
import '../../domain/models/deal_stage.dart';
import '../../domain/utils/contact_utils.dart';
import '../../domain/utils/date_utils.dart';
import '../../domain/utils/money_format.dart';
import '../../services/pdf_statement_service.dart';
import '../../state/crm_controller.dart';
import '../widgets/crm_widgets.dart';
import 'followup_sheet.dart';
import 'payment_sheet.dart';

class DealDetailSheet extends StatefulWidget {
  const DealDetailSheet({
    super.key,
    required this.controller,
    required this.dealId,
  });

  final CrmController controller;
  final String dealId;

  @override
  State<DealDetailSheet> createState() => _DealDetailSheetState();
}

class _DealDetailSheetState extends State<DealDetailSheet> {
  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _quoteRefCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _newNoteCtrl = TextEditingController();

  bool _initialized = false;
  bool _amountUnlocked = false;
  bool _busy = false;
  String _error = '';

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    _quoteRefCtrl.dispose();
    _notesCtrl.dispose();
    _newNoteCtrl.dispose();
    super.dispose();
  }

  DealModel? get _deal {
    for (final d in widget.controller.activeDeals) {
      if (d.id == widget.dealId) return d;
    }
    return null;
  }

  void _syncFields(DealModel deal) {
    if (_initialized) return;
    _initialized = true;
    _titleCtrl.text = deal.workTitle;
    _amountCtrl.text = MoneyFormat.paiseToEditable(deal.effectiveAmountPaise);
    _quoteRefCtrl.text = deal.externalQuoteRef;
    _notesCtrl.text = deal.notes;
    _amountUnlocked = !deal.amountLocked;
  }

  Future<void> _saveDetails(DealModel deal) async {
    setState(() {
      _busy = true;
      _error = '';
    });
    try {
      final title = _titleCtrl.text.trim();
      if (title.isEmpty) throw const FormatException('Enter a work title.');
      final amountPaise = MoneyFormat.parseAmountToPaise(_amountCtrl.text);

      final isConfirmed =
          deal.stage == DealStage.confirmedWorking ||
          deal.stage == DealStage.completed;
      final nextQuoted = isConfirmed ? deal.quotedAmountPaise : amountPaise;
      final nextConfirmed = isConfirmed
          ? amountPaise
          : deal.confirmedAmountPaise;
      final nextLocked = isConfirmed ? (amountPaise > 0) : deal.amountLocked;

      MoneyFormat.validateSettlement(
        targetStage: deal.stage,
        effectiveAmountPaise: nextConfirmed > 0 ? nextConfirmed : nextQuoted,
        receivedAmountPaise: deal.receivedAmountPaise,
      );

      final refRaw = _quoteRefCtrl.text.trim();
      final looksLikeScheme = RegExp(
        r'^[a-zA-Z][a-zA-Z0-9+.-]*:',
      ).hasMatch(refRaw);
      if (looksLikeScheme && ContactUtils.secureHttpsUrl(refRaw) == null) {
        throw const FormatException('Use HTTPS for external quotation links.');
      }

      await widget.controller.saveDeal(
        deal.copyWith(
          workTitle: title,
          quotedAmountPaise: nextQuoted,
          confirmedAmountPaise: nextConfirmed,
          amountLocked: nextLocked,
          externalQuoteRef: refRaw,
          notes: _notesCtrl.text.trim(),
        ),
      );
      if (mounted) {
        if (isConfirmed) {
          setState(() => _amountUnlocked = false);
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Deal saved')));
      }
    } catch (e) {
      setState(() => _error = ContactUtils.friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _changeStage(DealModel deal, DealStage target) async {
    if (target == deal.stage) return;
    var lostReason = '';
    var lostExtraNote = '';
    if (target == DealStage.lost) {
      final picked = await _promptLostReason();
      if (picked == null) return;
      lostReason = picked.reason;
      lostExtraNote = picked.note;
    }

    setState(() {
      _busy = true;
      _error = '';
    });
    try {
      await widget.controller.advanceStage(
        deal: deal,
        targetStage: target,
        lostReason: lostReason,
      );
      if (lostExtraNote.isNotEmpty) {
        await widget.controller.addNote(deal, 'Loss Note: $lostExtraNote');
      }
      if (target == DealStage.confirmedWorking) {
        setState(() => _amountUnlocked = false);
      }
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Moved to ${target.label}')));
      }
    } catch (e) {
      setState(() => _error = ContactUtils.friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<({String reason, String note})?> _promptLostReason() async {
    const presets = [
      'Price High',
      'Competitor',
      'Project Delayed',
      'Out of Area',
      'Other',
    ];
    var selected = presets.first;
    final noteCtrl = TextEditingController();
    final res = await showDialog<({String reason, String note})>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Mark Deal as Lost'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                initialValue: selected,
                items: presets
                    .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setDialogState(() => selected = v);
                },
                decoration: const InputDecoration(labelText: 'Primary Reason'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: noteCtrl,
                decoration: const InputDecoration(
                  labelText: 'Brief note (optional)',
                  hintText: 'e.g. Client postponed to next quarter',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx, (
                  reason: selected,
                  note: noteCtrl.text.trim(),
                ));
              },
              child: const Text('Mark Lost'),
            ),
          ],
        ),
      ),
    );
    noteCtrl.dispose();
    return res;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final deal = _deal;
        if (deal == null) {
          return const SafeArea(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('This deal was moved to Trash or removed.'),
            ),
          );
        }
        _syncFields(deal);
        final client = widget.controller.clientsById[deal.clientId];
        final p = context.palette;
        final payments =
            (widget.controller.snapshot?.payments ?? const <DealPaymentModel>[])
                .where((pay) => pay.dealId == deal.id)
                .toList()
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        final activities =
            (widget.controller.snapshot?.activities ??
                    const <DealActivityModel>[])
                .where((act) => act.dealId == deal.id)
                .toList()
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        final isConfirmedOrDone =
            deal.stage == DealStage.confirmedWorking ||
            deal.stage == DealStage.completed;
        final amountReadOnly = isConfirmedOrDone && !_amountUnlocked;

        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.9,
          minChildSize: 0.55,
          maxChildSize: 0.96,
          builder: (context, scrollCtrl) => SafeArea(
            top: false,
            child: ListView(
              controller: scrollCtrl,
              padding: EdgeInsets.fromLTRB(
                16,
                12,
                16,
                24 + MediaQuery.viewInsetsOf(context).bottom,
              ),
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: p.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StagePill(stage: deal.stage),
                          const SizedBox(height: 8),
                          Text(
                            deal.workTitle,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (client != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 3),
                              child: Text(
                                '${client.name} · ${client.phone}'
                                '${client.locality.isNotEmpty ? ' · ${client.locality}' : ''}',
                                style: TextStyle(color: p.muted, fontSize: 13),
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                QuickActionRow(
                  client: client,
                  deal: deal,
                  companyName: widget.controller.profile.displayName,
                  onPay: () => showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => RecordPaymentSheet(
                      controller: widget.controller,
                      deal: deal,
                    ),
                  ),
                  onDone: deal.stage.isClosed
                      ? null
                      : () async {
                          final undo = await widget.controller.markFollowupDone(
                            deal,
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text(
                                  'Follow-up marked done & alert cleared',
                                ),
                                action: SnackBarAction(
                                  label: undo.label,
                                  onPressed: () => undo.onUndo(),
                                ),
                              ),
                            );
                          }
                        },
                  onReschedule: deal.stage == DealStage.lost
                      ? null
                      : () => showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          builder: (_) => FollowupScheduleSheet(
                            controller: widget.controller,
                            deal: deal,
                          ),
                        ),
                ),
                const SizedBox(height: 16),
                const Text(
                  '6-Stage Follow-Up Flow',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: DealStage.values.map((s) {
                    final active = s == deal.stage;
                    return ChoiceChip(
                      label: Text(s.label),
                      selected: active,
                      onSelected: _busy ? null : (_) => _changeStage(deal, s),
                    );
                  }).toList(),
                ),
                if (deal.stage == DealStage.lost &&
                    deal.lostReason.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: p.dangerSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Loss Reason: ${deal.lostReason}',
                      style: TextStyle(
                        color: p.danger,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                TextField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(labelText: 'Work Title'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _amountCtrl,
                        readOnly: amountReadOnly,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: isConfirmedOrDone
                              ? 'Confirmed Deal Amount (₹)'
                              : deal.stage == DealStage.quotationSent
                              ? 'Quoted Amount (₹)'
                              : 'Estimated / Quoted Amount (₹)',
                          helperText: amountReadOnly
                              ? 'Locked on confirmation'
                              : null,
                        ),
                      ),
                    ),
                    if (isConfirmedOrDone) ...[
                      const SizedBox(width: 8),
                      IconButton.outlined(
                        tooltip: _amountUnlocked
                            ? 'Lock amount'
                            : 'Unlock to edit',
                        onPressed: () =>
                            setState(() => _amountUnlocked = !_amountUnlocked),
                        icon: Icon(
                          _amountUnlocked ? Icons.lock_open : Icons.lock,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _quoteRefCtrl,
                  decoration: const InputDecoration(
                    labelText: 'External Quote Link or Book Ref (Optional)',
                    hintText: 'https://... or Quote #',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _notesCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Site Visit / RFQ / Work Notes',
                  ),
                ),
                if (_error.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(_error, style: TextStyle(color: p.danger, fontSize: 13)),
                ],
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _busy ? null : () => _saveDetails(deal),
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Save Deal Changes'),
                ),
                const Divider(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Payments & Balance',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        builder: (_) => RecordPaymentSheet(
                          controller: widget.controller,
                          deal: deal,
                        ),
                      ),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Payment'),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: p.surfaceSoft,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _MetricMini(
                          'Confirmed',
                          MoneyFormat.formatInr(deal.effectiveAmountPaise),
                        ),
                      ),
                      Expanded(
                        child: _MetricMini(
                          'Received',
                          MoneyFormat.formatInr(deal.receivedAmountPaise),
                        ),
                      ),
                      Expanded(
                        child: _MetricMini(
                          'Balance Due',
                          MoneyFormat.formatInr(deal.pendingPaise),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                ...payments.map(
                  (pay) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      '${MoneyFormat.formatInr(pay.amountPaise)} · ${pay.paymentMode}',
                      style: AppTheme.monoStyle(
                        size: 14,
                        weight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      '${AppDateUtils.formatDate(pay.paymentDate)} · ${pay.receiptNumber}'
                      '${pay.referenceNote.isNotEmpty ? ' · ${pay.referenceNote}' : ''}',
                    ),
                    trailing: IconButton(
                      tooltip: 'Share Receipt PDF',
                      icon: const Icon(Icons.picture_as_pdf_outlined),
                      onPressed: () async {
                        final bytes =
                            await PdfStatementService.buildReceiptBytes(
                              profile: widget.controller.profile,
                              payment: pay,
                              deal: deal,
                              client: client,
                            );
                        final saved = await PdfStatementService.sharePdf(
                          bytes: bytes,
                          fileName: '${pay.receiptNumber}.pdf',
                          subject: 'Payment Receipt ${pay.receiptNumber}',
                        );
                        if (saved != null && context.mounted) {
                          showSavedFileSnackBar(context, saved, 'Receipt PDF');
                        }
                      },
                    ),
                  ),
                ),
                const Divider(height: 28),
                const Text(
                  'Follow-Up Log & Notes',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _newNoteCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Add a quick note…',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () async {
                        final txt = _newNoteCtrl.text.trim();
                        if (txt.isEmpty) return;
                        _newNoteCtrl.clear();
                        await widget.controller.addNote(deal, txt);
                      },
                      child: const Text('Add'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...activities.map(
                  (act) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: p.surfaceSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${act.activityType} · ${AppDateUtils.formatTimestamp(act.createdAt)}',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: p.muted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            act.note,
                            style: const TextStyle(fontSize: 13.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Move deal to Trash?'),
                        content: const Text(
                          'You can restore it within 30 days from Settings → Trash Bin.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Move to Trash'),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await widget.controller.trashDeal(deal);
                      if (context.mounted) Navigator.of(context).pop();
                    }
                  },
                  icon: Icon(Icons.delete_outline, color: p.danger),
                  label: Text(
                    'Move to Trash',
                    style: TextStyle(color: p.danger),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MetricMini extends StatelessWidget {
  const _MetricMini(this.label, this.value);
  final String label;
  final String value;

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
          style: AppTheme.monoStyle(size: 13.5, weight: FontWeight.w800),
        ),
      ],
    );
  }
}
