import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/crm_models.dart';
import '../../domain/models/deal_stage.dart';
import '../../domain/utils/contact_utils.dart';
import '../../domain/utils/date_utils.dart';
import '../../domain/utils/money_format.dart';
import '../../state/crm_controller.dart';
import '../sheets/client_edit_sheet.dart';
import '../sheets/deal_detail_sheet.dart';
import '../sheets/followup_sheet.dart';
import '../sheets/payment_sheet.dart';
import '../sheets/quick_add_sheet.dart';
import '../widgets/crm_widgets.dart';

enum _PipelineView { list, board, clients }

class PipelineTab extends StatefulWidget {
  const PipelineTab({super.key, required this.controller});
  final CrmController controller;

  @override
  State<PipelineTab> createState() => _PipelineTabState();
}

class _PipelineTabState extends State<PipelineTab> {
  final _searchCtrl = TextEditingController();
  final _searchFocus = FocusNode();
  final _kanbanScrollCtrl = ScrollController();
  _PipelineView _view = _PipelineView.list;
  String _stageFilter = 'active';

  @override
  void initState() {
    super.initState();
    widget.controller.searchFocusTick.addListener(_onSearchFocusShortcut);
  }

  void _onSearchFocusShortcut() {
    if (widget.controller.selectedTabIndex == 1 && mounted) {
      _searchFocus.requestFocus();
    }
  }

  @override
  void dispose() {
    widget.controller.searchFocusTick.removeListener(_onSearchFocusShortcut);
    _searchFocus.dispose();
    _kanbanScrollCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _matches(DealModel deal, ClientModel? client) {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return true;
    return [
      deal.workTitle,
      client?.name ?? '',
      client?.phone ?? '',
      client?.locality ?? '',
    ].any((s) => s.toLowerCase().contains(q));
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final clientsById = c.clientsById;
    final allDeals = c.activeDeals;
    final compact = c.preferences.compactMode;

    final filteredDeals = allDeals.where((d) {
      final matchesStage = _stageFilter == 'active'
          ? d.stage.isActive
          : _stageFilter == 'all' || d.stage.dbValue == _stageFilter;
      return matchesStage && _matches(d, clientsById[d.clientId]);
    }).toList()..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    final filteredClients =
        c.activeClients.where((client) {
          final q = _searchCtrl.text.trim().toLowerCase();
          if (q.isEmpty) return true;
          return [
            client.name,
            client.phone,
            client.locality,
            client.companyName,
          ].any((s) => s.toLowerCase().contains(q));
        }).toList()..sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: SegmentedButton<_PipelineView>(
                      segments: const [
                        ButtonSegment(
                          value: _PipelineView.list,
                          label: Text('List'),
                        ),
                        ButtonSegment(
                          value: _PipelineView.board,
                          label: Text('6-Stage'),
                        ),
                        ButtonSegment(
                          value: _PipelineView.clients,
                          label: Text('Clients'),
                        ),
                      ],
                      selected: {_view},
                      onSelectionChanged: (s) =>
                          setState(() => _view = s.first),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _searchCtrl,
                focusNode: _searchFocus,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: _view == _PipelineView.clients
                      ? 'Search clients by name, phone or locality…'
                      : 'Search deals, clients or locality…',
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
              if (_view != _PipelineView.clients) ...[
                const SizedBox(height: 10),
                SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _StageFilterChip(
                        label:
                            'Active (${allDeals.where((d) => d.stage.isActive).length})',
                        selected: _stageFilter == 'active',
                        onTap: () => setState(() => _stageFilter = 'active'),
                      ),
                      const SizedBox(width: 6),
                      _StageFilterChip(
                        label: 'All (${allDeals.length})',
                        selected: _stageFilter == 'all',
                        onTap: () => setState(() => _stageFilter = 'all'),
                      ),
                      for (final stage in DealStage.values) ...[
                        const SizedBox(width: 6),
                        _StageFilterChip(
                          label:
                              '${stage.label} (${allDeals.where((d) => d.stage == stage).length})',
                          selected: _stageFilter == stage.dbValue,
                          onTap: () =>
                              setState(() => _stageFilter = stage.dbValue),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: _view == _PipelineView.clients
              ? _buildClientsList(context, filteredClients, allDeals)
              : _view == _PipelineView.board
              ? _buildKanbanBoard(context, filteredDeals, clientsById)
              : _buildDealsList(context, filteredDeals, clientsById, compact),
        ),
      ],
    );
  }

  Widget _buildDealsList(
    BuildContext context,
    List<DealModel> deals,
    Map<String, ClientModel> clientsById,
    bool compact,
  ) {
    final p = context.palette;
    final c = widget.controller;
    if (deals.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(14),
        children: [
          EmptyStateCard(
            icon: Icons.work_outline_rounded,
            title: 'No deals match this filter',
            subtitle: 'Tap + Quick Add to log a new client inquiry.',
            action: FilledButton.icon(
              onPressed: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) => QuickAddInquirySheet(controller: c),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Quick Add Inquiry'),
            ),
          ),
        ],
      );
    }

    final isWide = MediaQuery.sizeOf(context).width >= 1000;
    Widget buildDealCard(DealModel deal) {
      final client = clientsById[deal.clientId];
      return Card(
        child: InkWell(
          onTap: () => showCrmSheet(
            context: context,
            builder: (_) => DealDetailSheet(controller: c, dealId: deal.id),
          ),
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: EdgeInsets.all(compact ? 12 : 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    StagePill(stage: deal.stage),
                    if (deal.nextFollowupDate != null)
                      Text(
                        '${AppDateUtils.formatDate(deal.nextFollowupDate)}'
                        '${deal.reminderTime != null ? ' · ${AppDateUtils.formatTime12(deal.reminderTime)}' : ''}',
                        style: TextStyle(fontSize: 12, color: p.muted),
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
                  '${(client?.locality ?? '').isNotEmpty ? ' · ${client!.locality}' : ''}',
                  style: TextStyle(fontSize: 13, color: p.muted),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          deal.stage == DealStage.confirmedWorking ||
                                  deal.stage == DealStage.completed
                              ? 'Confirmed'
                              : 'Quoted',
                          style: TextStyle(fontSize: 11, color: p.muted),
                        ),
                        Text(
                          MoneyFormat.formatInr(deal.effectiveAmountPaise),
                          style: AppTheme.monoStyle(
                            size: 14,
                            weight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Balance Due',
                          style: TextStyle(fontSize: 11, color: p.muted),
                        ),
                        Text(
                          MoneyFormat.formatInr(deal.pendingPaise),
                          style: AppTheme.monoStyle(
                            size: 14,
                            weight: FontWeight.w800,
                            color: deal.pendingPaise > 0 ? p.warn : p.success,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                QuickActionRow(
                  client: client,
                  deal: deal,
                  companyName: c.profile.displayName,
                  onPay: () => showCrmSheet(
                    context: context,
                    builder: (_) =>
                        RecordPaymentSheet(controller: c, deal: deal),
                  ),
                  onDone: deal.stage.isClosed
                      ? null
                      : () async {
                          final undo = await c.markFollowupDone(deal);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context)
                              ..clearSnackBars()
                              ..showSnackBar(
                                SnackBar(
                                  content: const Text('Follow-up marked done'),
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
                      : () => showCrmSheet(
                          context: context,
                          builder: (_) =>
                              FollowupScheduleSheet(controller: c, deal: deal),
                        ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (isWide) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
        child: LayoutBuilder(
          builder: (context, constraints) {
            const gap = 12.0;
            final cols = constraints.maxWidth >= 1320 ? 3 : 2;
            final cardWidth = (constraints.maxWidth - gap * (cols - 1)) / cols;
            return Wrap(
              spacing: gap,
              runSpacing: compact ? 8 : 11,
              children: [
                for (final deal in deals)
                  SizedBox(width: cardWidth, child: buildDealCard(deal)),
              ],
            );
          },
        ),
      );
    }

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 96),
          sliver: SliverList.separated(
            itemCount: deals.length,
            separatorBuilder: (_, _) => SizedBox(height: compact ? 8 : 11),
            itemBuilder: (context, index) => buildDealCard(deals[index]),
          ),
        ),
      ],
    );
  }

  Widget _buildKanbanBoard(
    BuildContext context,
    List<DealModel> deals,
    Map<String, ClientModel> clientsById,
  ) {
    final p = context.palette;
    final c = widget.controller;
    final visibleStages = _stageFilter == 'active'
        ? DealStage.values.where((s) => s.isActive).toList()
        : _stageFilter == 'all'
        ? DealStage.values
        : DealStage.values.where((s) => s.dbValue == _stageFilter).toList();

    return Scrollbar(
      controller: _kanbanScrollCtrl,
      thumbVisibility: MediaQuery.sizeOf(context).width >= 900,
      child: ListView.separated(
        controller: _kanbanScrollCtrl,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 96),
        itemCount: visibleStages.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, idx) {
          final stage = visibleStages[idx];
          final rows = deals.where((d) => d.stage == stage).toList();
          final totalPaise = rows.fold<int>(
            0,
            (s, d) => s + d.effectiveAmountPaise,
          );

          return SizedBox(
            width: 278,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.surfaceSoft,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: StagePill(stage: stage)),
                      Text(
                        '${rows.length}',
                        style: AppTheme.monoStyle(
                          size: 13,
                          weight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    MoneyFormat.formatInr(totalPaise),
                    style: AppTheme.monoStyle(size: 12.5, color: p.muted),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: rows.isEmpty
                        ? Center(
                            child: Text(
                              'No deals here',
                              style: TextStyle(color: p.muted, fontSize: 13),
                            ),
                          )
                        : ListView.separated(
                            itemCount: rows.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, i) {
                              final d = rows[i];
                              final client = clientsById[d.clientId];
                              return Card(
                                child: InkWell(
                                  onTap: () => showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    builder: (_) => DealDetailSheet(
                                      controller: c,
                                      dealId: d.id,
                                    ),
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          d.workTitle,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          client?.name ?? 'Client',
                                          style: TextStyle(
                                            color: p.muted,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          MoneyFormat.formatInr(
                                            d.effectiveAmountPaise,
                                          ),
                                          style: AppTheme.monoStyle(
                                            size: 13,
                                            weight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildClientsList(
    BuildContext context,
    List<ClientModel> clients,
    List<DealModel> allDeals,
  ) {
    final p = context.palette;
    final c = widget.controller;
    final dealCounts = <String, int>{};
    for (final d in allDeals) {
      dealCounts[d.clientId] = (dealCounts[d.clientId] ?? 0) + 1;
    }

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 96),
          sliver: SliverList.list(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: () => showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => ClientEditSheet(controller: c),
                  ),
                  icon: const Icon(Icons.person_add_outlined, size: 18),
                  label: const Text('Add Client'),
                ),
              ),
              const SizedBox(height: 8),
              if (clients.isEmpty)
                const EmptyStateCard(
                  icon: Icons.people_outline,
                  title: 'No clients found',
                  subtitle: 'Add a client or create an inquiry.',
                )
              else
                for (final client in clients)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: InkWell(
                        onTap: () => showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          builder: (_) =>
                              ClientEditSheet(controller: c, client: client),
                        ),
                        borderRadius: BorderRadius.circular(14),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      client.name,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${client.phone}'
                                      '${client.locality.isNotEmpty ? ' · ${client.locality}' : ''}',
                                      style: TextStyle(
                                        color: p.muted,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${dealCounts[client.id] ?? 0} linked deal(s)',
                                      style: TextStyle(
                                        color: p.accent,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () => launchExternalSafely(
                                  context,
                                  ContactUtils.buildCallUri(client.phone),
                                ),
                                icon: const Icon(Icons.call_outlined),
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

class _StageFilterChip extends StatelessWidget {
  const _StageFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ChoiceChip(
      label: Text(label, style: const TextStyle(fontSize: 12.5)),
      selected: selected,
      selectedColor: p.accentSoft,
      onSelected: (_) => onTap(),
    );
  }
}
