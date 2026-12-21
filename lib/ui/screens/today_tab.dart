import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/crm_models.dart';
import '../../domain/models/deal_stage.dart';
import '../../domain/services/reminder_engine.dart';
import '../../domain/utils/contact_utils.dart';
import '../../domain/utils/date_utils.dart';
import '../../domain/utils/money_format.dart';
import '../../state/crm_controller.dart';
import '../sheets/deal_detail_sheet.dart';
import '../sheets/followup_sheet.dart';
import '../sheets/payment_sheet.dart';
import '../sheets/quick_add_sheet.dart';
import '../widgets/crm_widgets.dart';

class TodayTab extends StatefulWidget {
  const TodayTab({super.key, required this.controller});
  final CrmController controller;

  @override
  State<TodayTab> createState() => _TodayTabState();
}

class _TodayTabState extends State<TodayTab> {
  final _searchCtrl = TextEditingController();
  final _searchFocus = FocusNode();
  String _focusFilter = 'all';
  int _bannerIndex = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.searchFocusTick.addListener(_onSearchFocusShortcut);
  }

  void _onSearchFocusShortcut() {
    if (widget.controller.selectedTabIndex == 0 && mounted) {
      _searchFocus.requestFocus();
    }
  }

  @override
  void dispose() {
    widget.controller.searchFocusTick.removeListener(_onSearchFocusShortcut);
    _searchFocus.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _matchesSearch(DealModel deal, ClientModel? client) {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return true;
    return [
      deal.workTitle,
      client?.name ?? '',
      client?.phone ?? '',
      client?.locality ?? '',
    ].any((field) => field.toLowerCase().contains(q));
  }

  Future<void> _handleDone(DealModel deal) async {
    final undo = await widget.controller.markFollowupDone(deal);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: const Text('Follow-up marked done & notification cleared'),
          action: SnackBarAction(
            label: undo.label,
            onPressed: () => undo.onUndo(),
          ),
        ),
      );
  }

  void _openDeal(DealModel deal) {
    showCrmSheet(
      context: context,
      builder: (_) =>
          DealDetailSheet(controller: widget.controller, dealId: deal.id),
    );
  }

  void _openFollowup(DealModel deal) async {
    final result = await showCrmSheet<Object?>(
      context: context,
      builder: (_) =>
          FollowupScheduleSheet(controller: widget.controller, deal: deal),
    );
    if (result is UndoAction && mounted) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: const Text('Follow-up marked done & notification cleared'),
            action: SnackBarAction(
              label: result.label,
              onPressed: () => result.onUndo(),
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = context.palette;
    final digest = c.reminderDigest;
    final today = digest.today;
    final clients = c.clientsById;
    final compact = c.preferences.compactMode;

    final matches = c.activeDeals
        .where(
          (d) =>
              d.stage != DealStage.lost &&
              _matchesSearch(d, clients[d.clientId]),
        )
        .toList();

    final urgentFiltered = digest.urgentItems
        .where((item) => _matchesSearch(item.deal, item.client))
        .toList();

    final overdueRows =
        matches
            .where(
              (d) =>
                  d.nextFollowupDate != null &&
                  d.nextFollowupDate!.compareTo(today) < 0,
            )
            .toList()
          ..sort((a, b) => a.nextFollowupDate!.compareTo(b.nextFollowupDate!));

    final dueTodayRows =
        matches.where((d) => d.nextFollowupDate == today).toList()..sort(
          (a, b) =>
              (a.reminderTime ?? '99:99').compareTo(b.reminderTime ?? '99:99'),
        );

    final inquiryRows = matches
        .where(
          (d) =>
              d.stage == DealStage.newInquiry &&
              (_focusFilter == 'inquiries' ||
                  d.nextFollowupDate == null ||
                  d.nextFollowupDate!.compareTo(today) > 0),
        )
        .toList();

    final collectionRows =
        matches
            .where(
              (d) =>
                  d.pendingPaise > 0 &&
                  d.stage != DealStage.newInquiry &&
                  (d.nextFollowupDate == null ||
                      d.nextFollowupDate!.compareTo(today) > 0),
            )
            .toList()
          ..sort((a, b) => b.pendingPaise.compareTo(a.pendingPaise));

    final sections = <({String title, List<DealModel> rows, bool overdue})>[
      if (_focusFilter == 'all' || _focusFilter == 'overdue')
        (title: 'Overdue Follow-Ups', rows: overdueRows, overdue: true),
      if (_focusFilter == 'all' || _focusFilter == 'today')
        (title: 'Due Today', rows: dueTodayRows, overdue: false),
      if (_focusFilter == 'all' || _focusFilter == 'inquiries')
        (
          title: _focusFilter == 'inquiries'
              ? 'Pending New Inquiries'
              : 'New Inquiries (3x Daily Reminders)',
          rows: inquiryRows,
          overdue: false,
        ),
      if (_focusFilter == 'all')
        (title: 'Pending Balances', rows: collectionRows, overdue: false),
    ];

    final visibleSections = _focusFilter == 'all'
        ? sections.where((s) => s.rows.isNotEmpty).toList()
        : sections;

    final isWide = MediaQuery.sizeOf(context).width >= 1000;

    return RefreshIndicator(
      onRefresh: () => c.canSyncRemote ? c.syncNow() : Future.value(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              isWide ? 24 : 14,
              14,
              isWide ? 24 : 14,
              96,
            ),
            sliver: SliverList.list(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _SummaryStripTile(
                        label: 'Pending Inquiries',
                        value: digest.pendingInquiries,
                        selected: _focusFilter == 'inquiries',
                        onTap: () => setState(
                          () => _focusFilter = _focusFilter == 'inquiries'
                              ? 'all'
                              : 'inquiries',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SummaryStripTile(
                        label: 'Due Today',
                        value: digest.dueToday,
                        selected: _focusFilter == 'today',
                        onTap: () => setState(
                          () => _focusFilter = _focusFilter == 'today'
                              ? 'all'
                              : 'today',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SummaryStripTile(
                        label: 'Overdue',
                        value: digest.overdue,
                        alert: digest.overdue > 0,
                        selected: _focusFilter == 'overdue',
                        onTap: () => setState(
                          () => _focusFilter = _focusFilter == 'overdue'
                              ? 'all'
                              : 'overdue',
                        ),
                      ),
                    ),
                  ],
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  child: urgentFiltered.isEmpty
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: _SmartReminderBanner(
                            items: urgentFiltered,
                            index: _bannerIndex,
                            companyName: c.profile.displayName,
                            onIndexChanged: (next) =>
                                setState(() => _bannerIndex = next),
                            onOpenDeal: () => _openDeal(
                              urgentFiltered[_bannerIndex.clamp(
                                    0,
                                    urgentFiltered.length - 1,
                                  )]
                                  .deal,
                            ),
                            onDone: () => _handleDone(
                              urgentFiltered[_bannerIndex.clamp(
                                    0,
                                    urgentFiltered.length - 1,
                                  )]
                                  .deal,
                            ),
                            onReschedule: () => _openFollowup(
                              urgentFiltered[_bannerIndex.clamp(
                                    0,
                                    urgentFiltered.length - 1,
                                  )]
                                  .deal,
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchCtrl,
                  focusNode: _searchFocus,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search client, phone, locality or work…',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchCtrl.text.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close),
                          ),
                  ),
                ),
                if (_focusFilter != 'all') ...[
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Filtered view active',
                        style: TextStyle(
                          color: p.accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _focusFilter = 'all'),
                        child: const Text('Show all'),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 10),
                if (visibleSections.isEmpty)
                  EmptyStateCard(
                    icon: Icons.check_circle_outline_rounded,
                    title: _searchCtrl.text.isNotEmpty
                        ? 'No matching follow-ups'
                        : 'All caught up for today',
                    subtitle:
                        'Add a quick inquiry to start tracking 6-stage follow-ups.',
                    action: FilledButton.icon(
                      onPressed: () => showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        builder: (_) => QuickAddInquirySheet(controller: c),
                      ),
                      icon: const Icon(Icons.add),
                      label: const Text('Quick Add Inquiry'),
                    ),
                  )
                else
                  for (final section in visibleSections) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 12, bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              section.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: p.surfaceSoft,
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(color: p.border),
                            ),
                            child: Text(
                              '${section.rows.length}',
                              style: AppTheme.monoStyle(
                                size: 12,
                                weight: FontWeight.w700,
                                color: p.muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (section.rows.isEmpty)
                      const EmptyStateCard(
                        icon: Icons.done_all_rounded,
                        title: 'Nothing due in this view',
                      )
                    else if (isWide)
                      LayoutBuilder(
                        builder: (context, constraints) {
                          const gap = 12.0;
                          final cols = constraints.maxWidth >= 1320 ? 3 : 2;
                          final cardWidth =
                              (constraints.maxWidth - gap * (cols - 1)) / cols;
                          return Wrap(
                            spacing: gap,
                            runSpacing: compact ? 8 : 11,
                            children: [
                              for (final deal in section.rows)
                                SizedBox(
                                  width: cardWidth,
                                  child: _TodayDealCard(
                                    deal: deal,
                                    client: clients[deal.clientId],
                                    today: today,
                                    overdue:
                                        section.overdue ||
                                        (deal.nextFollowupDate != null &&
                                            deal.nextFollowupDate!.compareTo(
                                                  today,
                                                ) <
                                                0),
                                    compact: compact,
                                    companyName: c.profile.displayName,
                                    onTap: () => _openDeal(deal),
                                    onDone: () => _handleDone(deal),
                                    onReschedule: () => _openFollowup(deal),
                                    onPay: () => showCrmSheet(
                                      context: context,
                                      builder: (_) => RecordPaymentSheet(
                                        controller: c,
                                        deal: deal,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      )
                    else
                      for (final deal in section.rows)
                        Padding(
                          padding: EdgeInsets.only(bottom: compact ? 8 : 11),
                          child: _TodayDealCard(
                            deal: deal,
                            client: clients[deal.clientId],
                            today: today,
                            overdue:
                                section.overdue ||
                                (deal.nextFollowupDate != null &&
                                    deal.nextFollowupDate!.compareTo(today) <
                                        0),
                            compact: compact,
                            companyName: c.profile.displayName,
                            onTap: () => _openDeal(deal),
                            onDone: () => _handleDone(deal),
                            onReschedule: () => _openFollowup(deal),
                            onPay: () => showCrmSheet(
                              context: context,
                              builder: (_) =>
                                  RecordPaymentSheet(controller: c, deal: deal),
                            ),
                          ),
                        ),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryStripTile extends StatelessWidget {
  const _SummaryStripTile({
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
    this.alert = false,
  });

  final String label;
  final int value;
  final bool selected;
  final bool alert;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: selected ? p.accentSoft : p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: BorderSide(color: selected ? p.accent : p.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: p.muted,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$value',
                style: AppTheme.monoStyle(
                  size: 20,
                  weight: FontWeight.w800,
                  color: alert ? p.danger : p.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SmartReminderBanner extends StatelessWidget {
  const _SmartReminderBanner({
    required this.items,
    required this.index,
    required this.companyName,
    required this.onIndexChanged,
    required this.onOpenDeal,
    required this.onDone,
    required this.onReschedule,
  });

  final List<ReminderItem> items;
  final int index;
  final String companyName;
  final ValueChanged<int> onIndexChanged;
  final VoidCallback onOpenDeal;
  final VoidCallback onDone;
  final VoidCallback onReschedule;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final safeIdx = index.clamp(0, items.length - 1);
    final current = items[safeIdx];
    final isOverdue = current.kind == 'overdue';
    final borderColor = isOverdue ? p.danger : p.accent;
    final phoneUri = current.client != null
        ? ContactUtils.buildCallUri(current.client!.phone)
        : null;
    final waUri = current.client != null
        ? ContactUtils.buildWhatsAppUri(
            phone: current.client!.phone,
            message: ContactUtils.stageWhatsAppMessage(
              client: current.client!,
              deal: current.deal,
              companyName: companyName,
            ),
          )
        : null;

    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor.withValues(alpha: 0.55)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: isOverdue ? p.dangerSoft : p.accentSoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.notifications_active_outlined,
                    size: 17,
                    color: borderColor,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${items.length} Follow-${items.length == 1 ? 'Up' : 'Ups'} Due',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        current.reasonLabel,
                        style: TextStyle(
                          fontSize: 12,
                          color: isOverdue ? p.danger : p.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (items.length > 1) ...[
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () => onIndexChanged(
                      (safeIdx - 1 + items.length) % items.length,
                    ),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text(
                    '${safeIdx + 1}/${items.length}',
                    style: AppTheme.monoStyle(size: 12, color: p.muted),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () =>
                        onIndexChanged((safeIdx + 1) % items.length),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            InkWell(
              onTap: onOpenDeal,
              child: Row(
                children: [
                  StagePill(stage: current.deal.stage, compact: true),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${current.deal.workTitle} · ${current.client?.name ?? ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (phoneUri != null)
                  OutlinedButton.icon(
                    onPressed: () => launchExternalSafely(context, phoneUri),
                    icon: const Icon(Icons.call_outlined, size: 16),
                    label: const Text('Call'),
                  ),
                if (waUri != null)
                  OutlinedButton.icon(
                    onPressed: () => launchExternalSafely(context, waUri),
                    icon: Icon(
                      Icons.chat_bubble_outline,
                      size: 16,
                      color: p.success,
                    ),
                    label: Text('WhatsApp', style: TextStyle(color: p.success)),
                  ),
                FilledButton.icon(
                  onPressed: onDone,
                  icon: const Icon(Icons.check, size: 16),
                  label: const Text('Done'),
                ),
                OutlinedButton.icon(
                  onPressed: onReschedule,
                  icon: const Icon(Icons.schedule, size: 16),
                  label: const Text('Reschedule'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TodayDealCard extends StatelessWidget {
  const _TodayDealCard({
    required this.deal,
    required this.client,
    required this.today,
    required this.overdue,
    required this.compact,
    required this.companyName,
    required this.onTap,
    required this.onDone,
    required this.onReschedule,
    required this.onPay,
  });

  final DealModel deal;
  final ClientModel? client;
  final String today;
  final bool overdue;
  final bool compact;
  final String companyName;
  final VoidCallback onTap;
  final VoidCallback onDone;
  final VoidCallback onReschedule;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final dateText = deal.nextFollowupDate != null
        ? (deal.nextFollowupDate == today
              ? 'Due today'
              : AppDateUtils.formatDate(deal.nextFollowupDate))
        : '3x daily';
    final timeText = AppDateUtils.formatTime12(deal.reminderTime);

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: overdue ? p.danger.withValues(alpha: 0.6) : p.border,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: EdgeInsets.all(compact ? 12 : 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StagePill(stage: deal.stage),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: overdue ? p.dangerSoft : p.surfaceSoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            timeText.isEmpty
                                ? dateText
                                : '$dateText · $timeText',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: overdue ? p.danger : p.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (deal.pendingPaise > 0)
                    Text(
                      MoneyFormat.formatInr(deal.pendingPaise),
                      style: AppTheme.monoStyle(
                        size: 13.5,
                        weight: FontWeight.w800,
                        color: p.warn,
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
              const SizedBox(height: 2),
              Text(
                '${client?.name ?? 'Client'}'
                '${(client?.locality ?? '').isNotEmpty ? ' · ${client!.locality}' : ''}'
                '${(client?.phone ?? '').isNotEmpty ? ' · ${client!.phone}' : ''}',
                style: TextStyle(fontSize: 13, color: p.muted),
              ),
              const SizedBox(height: 10),
              QuickActionRow(
                client: client,
                deal: deal,
                companyName: companyName,
                onPay: onPay,
                onDone: onDone,
                onReschedule: onReschedule,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
