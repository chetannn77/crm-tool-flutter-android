import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/crm_models.dart';
import '../../domain/utils/date_utils.dart';
import '../../state/crm_controller.dart';
import '../widgets/crm_widgets.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.controller});
  final CrmController controller;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final TextEditingController _companyCtrl;
  late final TextEditingController _phoneCtrl;
  int _step = 0;
  ReminderSchedule _schedule = const ReminderSchedule();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final p = widget.controller.profile;
    _companyCtrl = TextEditingController(
      text: p.companyName == 'CRM TOOL' ? '' : p.companyName,
    );
    _phoneCtrl = TextEditingController(text: p.businessPhone);
    _schedule = widget.controller.preferences.schedule;
  }

  @override
  void dispose() {
    _companyCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime(
    String current,
    ValueChanged<String> onSelected,
  ) async {
    final parts = current.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 9,
      minute: int.tryParse(parts[1]) ?? 0,
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null) {
      final hh = picked.hour.toString().padLeft(2, '0');
      final mm = picked.minute.toString().padLeft(2, '0');
      onSelected('$hh:$mm');
    }
  }

  Future<void> _finish() async {
    setState(() => _busy = true);
    try {
      try {
        await widget.controller.notifications.requestPermissions();
      } catch (_) {
        // Permission check failure or unsupported desktop test should not block setup.
      }
      await widget.controller.completeOnboarding(
        companyName: _companyCtrl.text,
        phone: _phoneCtrl.text,
        schedule: _schedule,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BrandHeader(
                        companyName: _companyCtrl.text.trim().isEmpty
                            ? 'CRM TOOL'
                            : _companyCtrl.text.trim(),
                      ),
                      const SizedBox(height: 16),
                      LinearProgressIndicator(
                        value: _step == 0 ? 0.5 : 1.0,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      const SizedBox(height: 18),
                      if (_step == 0) ...[
                        const Text(
                          'Step 1 · Company Setup',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Shown in the top header and on exported PDF statements.',
                          style: TextStyle(color: p.muted, fontSize: 13.5),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _companyCtrl,
                          onChanged: (_) => setState(() {}),
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Business / Company Name',
                            hintText:
                                'e.g. Acme Builders (or leave for CRM TOOL)',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Business Phone (Optional)',
                            hintText: '+91 98765 43210',
                          ),
                        ),
                        const SizedBox(height: 20),
                        FilledButton(
                          onPressed: () => setState(() => _step = 1),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                          ),
                          child: const Text('Next: Reminder Times'),
                        ),
                      ] else ...[
                        const Text(
                          'Step 2 · 3x Daily Reminders',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Stay on top of New Inquiries, RFQs, and Quotes automatically.',
                          style: TextStyle(color: p.muted, fontSize: 13.5),
                        ),
                        const SizedBox(height: 12),
                        _SlotTile(
                          label: 'Morning',
                          time: _schedule.morningTime,
                          enabled: _schedule.morningEnabled,
                          onToggle: (v) => setState(
                            () => _schedule = _schedule.copyWith(
                              morningEnabled: v,
                            ),
                          ),
                          onPick: () => _pickTime(
                            _schedule.morningTime,
                            (t) => setState(
                              () => _schedule = _schedule.copyWith(
                                morningTime: t,
                              ),
                            ),
                          ),
                        ),
                        _SlotTile(
                          label: 'Afternoon',
                          time: _schedule.afternoonTime,
                          enabled: _schedule.afternoonEnabled,
                          onToggle: (v) => setState(
                            () => _schedule = _schedule.copyWith(
                              afternoonEnabled: v,
                            ),
                          ),
                          onPick: () => _pickTime(
                            _schedule.afternoonTime,
                            (t) => setState(
                              () => _schedule = _schedule.copyWith(
                                afternoonTime: t,
                              ),
                            ),
                          ),
                        ),
                        _SlotTile(
                          label: 'Evening',
                          time: _schedule.eveningTime,
                          enabled: _schedule.eveningEnabled,
                          onToggle: (v) => setState(
                            () => _schedule = _schedule.copyWith(
                              eveningEnabled: v,
                            ),
                          ),
                          onPick: () => _pickTime(
                            _schedule.eveningTime,
                            (t) => setState(
                              () => _schedule = _schedule.copyWith(
                                eveningTime: t,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: _busy
                                    ? null
                                    : () => setState(() => _step = 0),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size.fromHeight(48),
                                ),
                                child: const Text('Back'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: FilledButton(
                                onPressed: _busy ? null : _finish,
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size.fromHeight(48),
                                ),
                                child: _busy
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text('Get Started'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SlotTile extends StatelessWidget {
  const _SlotTile({
    required this.label,
    required this.time,
    required this.enabled,
    required this.onToggle,
    required this.onPick,
  });

  final String label;
  final String time;
  final bool enabled;
  final ValueChanged<bool> onToggle;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Checkbox(value: enabled, onChanged: (v) => onToggle(v ?? true)),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: OutlinedButton(
        onPressed: enabled ? onPick : null,
        child: Text(AppDateUtils.formatTime12(time)),
      ),
    );
  }
}
