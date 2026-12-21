import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/crm_models.dart';
import '../../domain/utils/contact_utils.dart';
import '../../domain/utils/date_utils.dart';
import '../../domain/utils/money_format.dart';
import '../../state/crm_controller.dart';

class QuickAddInquirySheet extends StatefulWidget {
  const QuickAddInquirySheet({super.key, required this.controller});
  final CrmController controller;

  @override
  State<QuickAddInquirySheet> createState() => _QuickAddInquirySheetState();
}

class _QuickAddInquirySheetState extends State<QuickAddInquirySheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _localityCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  ClientModel? _selectedExisting;
  String _followupDate = AppDateUtils.dateKey(DateTime.now());
  String? _reminderTime;
  bool _showOptional = false;
  bool _busy = false;
  String _error = '';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _localityCtrl.dispose();
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  ClientModel? get _duplicateClient {
    if (_selectedExisting != null) return null;
    final norm = ContactUtils.normalizePhone(_phoneCtrl.text);
    if (norm.isEmpty) return null;
    for (final c in widget.controller.activeClients) {
      if (ContactUtils.normalizePhone(c.phone) == norm) return c;
    }
    return null;
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_duplicateClient != null) {
      setState(
        () => _error = 'Tap "Use existing client" for this phone number.',
      );
      return;
    }
    setState(() {
      _busy = true;
      _error = '';
    });
    try {
      final quotedPaise = MoneyFormat.parseAmountToPaise(_amountCtrl.text);
      final normalizedPhone = _selectedExisting == null
          ? ContactUtils.normalizePhone(_phoneCtrl.text)
          : null;
      if (_selectedExisting == null && (normalizedPhone ?? '').isEmpty) {
        throw const FormatException('Enter a valid 10-digit mobile number.');
      }
      await widget.controller.quickAddInquiry(
        existingClient: _selectedExisting,
        newClientName: _nameCtrl.text,
        newClientPhone: normalizedPhone,
        locality: _localityCtrl.text,
        workTitle: _titleCtrl.text,
        quotedAmountPaise: quotedPaise,
        notes: _notesCtrl.text,
        followupDate: _followupDate,
        reminderTime: _reminderTime,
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
    final dup = _duplicateClient;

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
                  'Quick Add Inquiry',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  '3 quick fields — triggers 3x daily reminders until updated.',
                  style: TextStyle(fontSize: 13, color: p.muted),
                ),
                const SizedBox(height: 16),
                if (_selectedExisting != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: p.accentSoft,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: p.accent.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _selectedExisting!.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                _selectedExisting!.phone,
                                style: TextStyle(
                                  color: p.muted,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              setState(() => _selectedExisting = null),
                          child: const Text('Change'),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  TextFormField(
                    controller: _nameCtrl,
                    autofocus: true,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: '1. Client Name',
                      hintText: 'e.g. Rajesh Patel',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Enter client name'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: '2. Mobile Number',
                      hintText: '98765 43210',
                    ),
                    validator: (v) =>
                        ContactUtils.normalizePhone(v ?? '').isEmpty
                        ? 'Enter valid 10-digit or +91 number'
                        : null,
                  ),
                  if (dup != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: p.warnSoft,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: p.warn.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${dup.name} already uses ${dup.phone}.',
                              style: TextStyle(color: p.text, fontSize: 13),
                            ),
                          ),
                          FilledButton(
                            onPressed: () =>
                                setState(() => _selectedExisting = dup),
                            child: const Text('Use existing'),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _localityCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Locality / Site Address (Optional)',
                      hintText: 'e.g. Indiranagar, Bengaluru',
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                TextFormField(
                  controller: _titleCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: '3. Work Title',
                    hintText: 'e.g. Balcony Railing / Office Fit-out',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Enter work title'
                      : null,
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: () =>
                      setState(() => _showOptional = !_showOptional),
                  icon: Icon(
                    _showOptional ? Icons.expand_less : Icons.expand_more,
                  ),
                  label: const Text(
                    'Optional follow-up time, quote ₹ or notes',
                  ),
                ),
                if (_showOptional) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: DateTime.parse(
                                '${_followupDate}T12:00:00',
                              ),
                              firstDate: DateTime.now().subtract(
                                const Duration(days: 1),
                              ),
                              lastDate: DateTime.now().add(
                                const Duration(days: 365),
                              ),
                            );
                            if (picked != null) {
                              setState(
                                () => _followupDate = AppDateUtils.dateKey(
                                  picked,
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.calendar_today, size: 16),
                          label: Text(AppDateUtils.formatDate(_followupDate)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: const TimeOfDay(
                                hour: 10,
                                minute: 30,
                              ),
                            );
                            if (picked != null) {
                              final hh = picked.hour.toString().padLeft(2, '0');
                              final mm = picked.minute.toString().padLeft(
                                2,
                                '0',
                              );
                              setState(() => _reminderTime = '$hh:$mm');
                            }
                          },
                          icon: const Icon(Icons.access_time, size: 16),
                          label: Text(
                            _reminderTime == null
                                ? '3x Daily'
                                : AppDateUtils.formatTime12(_reminderTime),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _amountCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Estimated / Quoted Amount (₹)',
                      hintText: '0.00',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _notesCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Requirement Notes',
                    ),
                  ),
                ],
                if (_error.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(_error, style: TextStyle(color: p.danger, fontSize: 13)),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _busy ? null : _submit,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: _busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Save Inquiry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
