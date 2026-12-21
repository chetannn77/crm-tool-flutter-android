import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/crm_models.dart';
import '../../domain/utils/contact_utils.dart';
import '../../state/crm_controller.dart';

class ClientEditSheet extends StatefulWidget {
  const ClientEditSheet({super.key, required this.controller, this.client});

  final CrmController controller;
  final ClientModel? client;

  @override
  State<ClientEditSheet> createState() => _ClientEditSheetState();
}

class _ClientEditSheetState extends State<ClientEditSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _localityCtrl;
  late final TextEditingController _companyCtrl;
  late final TextEditingController _gstinCtrl;
  bool _busy = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    final c = widget.client;
    _nameCtrl = TextEditingController(text: c?.name ?? '');
    _phoneCtrl = TextEditingController(text: c?.phone ?? '');
    _localityCtrl = TextEditingController(text: c?.locality ?? '');
    _companyCtrl = TextEditingController(text: c?.companyName ?? '');
    _gstinCtrl = TextEditingController(text: c?.gstin ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _localityCtrl.dispose();
    _companyCtrl.dispose();
    _gstinCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = '';
    });
    try {
      final normPhone = ContactUtils.normalizePhone(_phoneCtrl.text);
      if (normPhone.isEmpty) {
        throw const FormatException(
          'Enter a valid 10-digit or +91 phone number.',
        );
      }
      final existingDup = widget.controller.activeClients.any(
        (c) =>
            c.id != widget.client?.id &&
            ContactUtils.normalizePhone(c.phone) == normPhone,
      );
      if (existingDup) {
        throw const FormatException(
          'Another client already uses this phone number.',
        );
      }

      final gst = _gstinCtrl.text.trim().toUpperCase();
      if (gst.isNotEmpty && !RegExp(r'^\d{2}[A-Z0-9]{13}$').hasMatch(gst)) {
        throw const FormatException('Enter a valid 15-character GSTIN.');
      }

      final now = DateTime.now().toUtc();
      final model =
          (widget.client ??
                  ClientModel(
                    id: widget.controller.repo.newId(),
                    workspaceId: widget.controller.workspaceId,
                    name: '',
                    phone: '',
                    createdAt: now,
                    updatedAt: now,
                  ))
              .copyWith(
                name: _nameCtrl.text.trim(),
                phone: normPhone,
                locality: _localityCtrl.text.trim(),
                companyName: _companyCtrl.text.trim(),
                gstin: gst,
              );

      await widget.controller.saveClient(model);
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
                Text(
                  widget.client == null ? 'Add Client' : 'Edit Client',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Client Name'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Enter client name'
                      : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Mobile Number'),
                  validator: (v) => ContactUtils.normalizePhone(v ?? '').isEmpty
                      ? 'Enter a valid phone number'
                      : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _localityCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Locality / Address (Optional)',
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _companyCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Company Name (Optional)',
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _gstinCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'GSTIN (Optional)',
                  ),
                ),
                if (_error.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(_error, style: TextStyle(color: p.danger, fontSize: 13)),
                ],
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: _busy ? null : _submit,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: Text(
                    widget.client == null ? 'Add Client' : 'Save Client',
                  ),
                ),
                if (widget.client != null) ...[
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () async {
                      await widget.controller.trashClient(widget.client!);
                      if (context.mounted) Navigator.of(context).pop();
                    },
                    child: Text(
                      'Move Client to Trash',
                      style: TextStyle(color: p.danger),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
