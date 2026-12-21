import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/crm_models.dart';
import '../../domain/utils/date_utils.dart';
import '../../state/crm_controller.dart';

class FollowupScheduleSheet extends StatefulWidget {
  const FollowupScheduleSheet({
    super.key,
    required this.controller,
    required this.deal,
  });

  final CrmController controller;
  final DealModel deal;

  @override
  State<FollowupScheduleSheet> createState() => _FollowupScheduleSheetState();
}

class _FollowupScheduleSheetState extends State<FollowupScheduleSheet> {
  late String _date;
  String? _time;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final today = AppDateUtils.dateKey(DateTime.now());
    final current = widget.deal.nextFollowupDate;
    _date = (current != null && current.compareTo(today) >= 0)
        ? current
        : today;
    _time = widget.deal.reminderTime;
  }

  Future<void> _saveReschedule() async {
    setState(() => _busy = true);
    try {
      await widget.controller.rescheduleFollowup(
        deal: widget.deal,
        nextDate: _date,
        reminderTime: _time,
      );
      if (mounted) Navigator.of(context).pop('rescheduled');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _markDone() async {
    setState(() => _busy = true);
    try {
      final undo = await widget.controller.markFollowupDone(widget.deal);
      if (mounted) Navigator.of(context).pop(undo);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final today = AppDateUtils.dateKey(DateTime.now());

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
              'Schedule Follow-Up',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            Text(
              widget.deal.workTitle,
              style: TextStyle(fontSize: 13.5, color: p.muted),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionChip(
                  label: const Text('Today'),
                  onPressed: () => setState(() => _date = today),
                ),
                ActionChip(
                  label: const Text('Tomorrow'),
                  onPressed: () =>
                      setState(() => _date = AppDateUtils.addDaysKey(today, 1)),
                ),
                ActionChip(
                  label: const Text('+2 Days'),
                  onPressed: () =>
                      setState(() => _date = AppDateUtils.addDaysKey(today, 2)),
                ),
                ActionChip(
                  label: const Text('Next Monday'),
                  onPressed: () =>
                      setState(() => _date = AppDateUtils.nextMondayKey(today)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.parse('${_date}T12:00:00'),
                        firstDate: DateTime.parse('${today}T00:00:00'),
                        lastDate: DateTime.now().add(const Duration(days: 730)),
                      );
                      if (picked != null) {
                        setState(() => _date = AppDateUtils.dateKey(picked));
                      }
                    },
                    icon: const Icon(Icons.calendar_today, size: 16),
                    label: Text(AppDateUtils.formatDate(_date)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: const TimeOfDay(hour: 10, minute: 30),
                      );
                      if (picked != null) {
                        final hh = picked.hour.toString().padLeft(2, '0');
                        final mm = picked.minute.toString().padLeft(2, '0');
                        setState(() => _time = '$hh:$mm');
                      }
                    },
                    icon: const Icon(Icons.access_time, size: 16),
                    label: Text(
                      _time == null
                          ? 'Exact Time (Opt)'
                          : AppDateUtils.formatTime12(_time),
                    ),
                  ),
                ),
              ],
            ),
            if (_time != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => setState(() => _time = null),
                  child: const Text('Clear exact time (use 3x daily)'),
                ),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : _markDone,
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Mark Done'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _busy ? null : _saveReschedule,
                    icon: const Icon(Icons.schedule),
                    label: const Text('Reschedule'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
