import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/crm_models.dart';
import '../../domain/utils/contact_utils.dart';
import '../../domain/utils/date_utils.dart';
import '../../domain/utils/money_format.dart';
import '../../state/crm_controller.dart';

class RecordPaymentSheet extends StatefulWidget {
  const RecordPaymentSheet({
    super.key,
    required this.controller,
    required this.deal,
  });

  final CrmController controller;
  final DealModel deal;

  @override
  State<RecordPaymentSheet> createState() => _RecordPaymentSheetState();
}

class _RecordPaymentSheetState extends State<RecordPaymentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _refCtrl = TextEditingController();
  String _mode = 'UPI';
  String _date = AppDateUtils.dateKey(DateTime.now());
  bool _busy = false;
  String _error = '';

  @override
  void dispose() {
    _amountCtrl.dispose();
    _refCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = '';
    });
    try {
      final paise = MoneyFormat.parseAmountToPaise(
        _amountCtrl.text,
        allowZero: false,
      );
      await widget.controller.recordPayment(
        deal: widget.deal,
        amountPaise: paise,
        paymentMode: _mode,
        paymentDate: _date,
        referenceNote: _refCtrl.text,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      setState(() => _error = ContactUtils.friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: p.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const Text(
                  'Record Payment',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.deal.workTitle,
                  style: TextStyle(color: p.muted, fontSize: 13.5),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: p.surfaceSoft,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pending Balance',
                            style: TextStyle(color: p.muted, fontSize: 12),
                          ),
                          Text(
                            MoneyFormat.formatInr(widget.deal.pendingPaise),
                            style: AppTheme.monoStyle(
                              size: 16,
                              weight: FontWeight.w800,
                              color: p.text,
                            ),
                          ),
                        ],
                      ),
                      if (widget.deal.pendingPaise > 0)
                        TextButton(
                          onPressed: () => setState(
                            () =>
                                _amountCtrl.text = MoneyFormat.paiseToEditable(
                                  widget.deal.pendingPaise,
                                ),
                          ),
                          child: const Text('Fill Full Balance'),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _amountCtrl,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Amount Received (₹)',
                    hintText: '0.00',
                  ),
                  validator: (v) {
                    try {
                      MoneyFormat.parseAmountToPaise(v ?? '', allowZero: false);
                      return null;
                    } catch (e) {
                      return e.toString().replaceFirst('FormatException: ', '');
                    }
                  },
                ),
                const SizedBox(height: 12),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'UPI', label: Text('UPI')),
                    ButtonSegment(value: 'Bank Transfer', label: Text('Bank')),
                    ButtonSegment(value: 'Cash', label: Text('Cash')),
                  ],
                  selected: {_mode},
                  onSelectionChanged: (s) => setState(() => _mode = s.first),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.parse('${_date}T12:00:00'),
                            firstDate: DateTime(2020),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setState(
                              () => _date = AppDateUtils.dateKey(picked),
                            );
                          }
                        },
                        icon: const Icon(Icons.calendar_today, size: 16),
                        label: Text(AppDateUtils.formatDate(_date)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _refCtrl,
                        decoration: const InputDecoration(
                          labelText: 'UTR / Note',
                          hintText: 'Optional',
                        ),
                      ),
                    ),
                  ],
                ),
                if (_error.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(_error, style: TextStyle(color: p.danger, fontSize: 13)),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _busy ? null : _submit,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: const Text('Save Payment'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
