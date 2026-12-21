import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../state/crm_controller.dart';
import '../sheets/quick_add_sheet.dart';
import '../widgets/crm_widgets.dart';
import '../widgets/update_dialog.dart';
import 'payments_tab.dart';
import 'pipeline_tab.dart';
import 'reports_tab.dart';
import 'settings_tab.dart';
import 'today_tab.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.controller});
  final CrmController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  bool _sidebarExpanded = true;

  void _openQuickAdd() {
    showCrmSheet<void>(
      context: context,
      builder: (_) => QuickAddInquirySheet(controller: widget.controller),
    );
  }

  Future<void> _openPasswordResetDialog(BuildContext context) async {
    final pwCtrl = TextEditingController();
    var error = '';
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: const Text('Set New Password'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Your password recovery link is verified. Enter a new password below.',
              ),
              const SizedBox(height: 12),
              TextField(
                controller: pwCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'New password (min 8 chars)',
                ),
              ),
              if (error.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  error,
                  style: TextStyle(color: ctx.palette.danger, fontSize: 12.5),
                ),
              ],
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () async {
                try {
                  await widget.controller.updatePassword(pwCtrl.text);
                  if (ctx.mounted) Navigator.pop(ctx);
                } on FormatException catch (e) {
                  setDialog(() => error = e.message);
                } catch (e) {
                  setDialog(() => error = '$e');
                }
              },
              child: const Text('Save Password'),
            ),
          ],
        ),
      ),
    );
    pwCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = context.palette;
    final idx = controllerTabSafe(c.selectedTabIndex);
    final digest = c.reminderDigest;
    final pendingSync = c.snapshot?.pendingSyncCount ?? 0;
    final update = c.updateResult;
    final showUpdateBanner =
        update != null && update.updateAvailable && !c.updateDismissed;
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    final tabs = [
      TodayTab(controller: c),
      PipelineTab(controller: c),
      PaymentsTab(controller: c),
      ReportsTab(controller: c),
      SettingsTab(controller: c),
    ];

    final contentBanners = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (c.recoveryMode)
          Container(
            width: double.infinity,
            color: p.accentSoft,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Icon(Icons.key_rounded, size: 18, color: p.accent),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Finish updating your password.',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
                TextButton(
                  onPressed: () => _openPasswordResetDialog(context),
                  child: const Text('Update'),
                ),
              ],
            ),
          ),
        ValueListenableBuilder<({String title, String body})?>(
          valueListenable: c.desktopBanner,
          builder: (context, banner, _) {
            if (banner == null) return const SizedBox.shrink();
            return Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: p.warnSoft,
                border: Border(bottom: BorderSide(color: p.border)),
              ),
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
              child: Row(
                children: [
                  Icon(
                    Icons.notifications_active_outlined,
                    size: 18,
                    color: p.warn,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${banner.title} — ${banner.body}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: c.dismissDesktopBanner,
                  ),
                ],
              ),
            );
          },
        ),
        if (showUpdateBanner)
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: p.accentSoft,
              border: Border(bottom: BorderSide(color: p.border)),
            ),
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
            child: Row(
              children: [
                Icon(Icons.system_update_rounded, size: 18, color: p.accent),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Update Available (v${update.latestVersion})',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (update.actionUrl.isNotEmpty)
                  TextButton(
                    onPressed: () => showUpdateInstallDialog(
                      context: context,
                      updater: c.updater,
                      update: update,
                    ),
                    child: Text(update.actionLabel),
                  ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: c.dismissUpdateBanner,
                ),
              ],
            ),
          ),
      ],
    );

    final syncPill = _SyncPill(
      localMode: c.localMode,
      syncing: c.syncing,
      pendingCount: pendingSync,
      hasError: c.syncError.isNotEmpty,
      onTap: () {
        if (c.syncError.isNotEmpty) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(c.syncError)));
        }
        c.syncNow();
      },
    );

    final scaffold = isWide
        ? Scaffold(
            body: Row(
              children: [
                _DesktopSidebar(
                  expanded: _sidebarExpanded,
                  selectedIndex: idx,
                  companyName: c.profile.displayName,
                  overdueCount: digest.overdue,
                  onToggleExpand: () =>
                      setState(() => _sidebarExpanded = !_sidebarExpanded),
                  onSelect: c.setTab,
                  onQuickAdd: _openQuickAdd,
                ),
                VerticalDivider(width: 1, thickness: 1, color: p.border),
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        height: 58,
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        decoration: BoxDecoration(
                          color: p.surface,
                          border: Border(bottom: BorderSide(color: p.border)),
                        ),
                        child: Row(
                          children: [
                            Text(
                              const [
                                'Today',
                                'Pipeline',
                                'Payments',
                                'Reports',
                                'Settings',
                              ][idx],
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Spacer(),
                            Tooltip(
                              message: 'Search (Ctrl+K)',
                              child: OutlinedButton.icon(
                                onPressed: c.requestSearchFocus,
                                icon: const Icon(Icons.search, size: 16),
                                label: const Text('Search  Ctrl+K'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: p.muted,
                                  visualDensity: VisualDensity.compact,
                                  side: BorderSide(color: p.border),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Tooltip(
                              message: 'Sync now (Ctrl+R / F5)',
                              child: syncPill,
                            ),
                          ],
                        ),
                      ),
                      contentBanners,
                      Expanded(
                        child: IndexedStack(index: idx, children: tabs),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        : Scaffold(
            appBar: AppBar(
              titleSpacing: 16,
              title: BrandHeader(companyName: c.profile.displayName),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: syncPill,
                ),
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Divider(height: 1, thickness: 1, color: p.border),
              ),
            ),
            body: Column(
              children: [
                contentBanners,
                Expanded(
                  child: IndexedStack(index: idx, children: tabs),
                ),
              ],
            ),
            floatingActionButton: (idx == 0 || idx == 1)
                ? FloatingActionButton.extended(
                    onPressed: _openQuickAdd,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text(
                      'Quick Inquiry',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  )
                : null,
            bottomNavigationBar: NavigationBar(
              selectedIndex: idx,
              onDestinationSelected: c.setTab,
              destinations: [
                NavigationDestination(
                  icon: Badge(
                    isLabelVisible: digest.overdue > 0,
                    label: Text('${digest.overdue}'),
                    child: const Icon(Icons.today_outlined),
                  ),
                  selectedIcon: Badge(
                    isLabelVisible: digest.overdue > 0,
                    label: Text('${digest.overdue}'),
                    child: const Icon(Icons.today_rounded),
                  ),
                  label: 'Today',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.view_kanban_outlined),
                  selectedIcon: Icon(Icons.view_kanban_rounded),
                  label: 'Pipeline',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.account_balance_wallet_outlined),
                  selectedIcon: Icon(Icons.account_balance_wallet_rounded),
                  label: 'Payments',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.assessment_outlined),
                  selectedIcon: Icon(Icons.assessment_rounded),
                  label: 'Reports',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings_rounded),
                  label: 'Settings',
                ),
              ],
            ),
          );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, control: true):
            c.requestSearchFocus,
        const SingleActivator(LogicalKeyboardKey.keyF, control: true):
            c.requestSearchFocus,
        const SingleActivator(LogicalKeyboardKey.keyN, control: true):
            _openQuickAdd,
        const SingleActivator(LogicalKeyboardKey.keyR, control: true): () =>
            c.syncNow(),
        const SingleActivator(LogicalKeyboardKey.f5): () => c.syncNow(),
        const SingleActivator(LogicalKeyboardKey.digit1, control: true): () =>
            c.setTab(0),
        const SingleActivator(LogicalKeyboardKey.digit2, control: true): () =>
            c.setTab(1),
        const SingleActivator(LogicalKeyboardKey.digit3, control: true): () =>
            c.setTab(2),
        const SingleActivator(LogicalKeyboardKey.digit4, control: true): () =>
            c.setTab(3),
        const SingleActivator(LogicalKeyboardKey.digit5, control: true): () =>
            c.setTab(4),
        const SingleActivator(LogicalKeyboardKey.escape): () {
          final nav = Navigator.of(context);
          if (nav.canPop()) nav.pop();
        },
      },
      child: Focus(autofocus: true, child: scaffold),
    );
  }

  int controllerTabSafe(int raw) => raw.clamp(0, 4);
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({
    required this.expanded,
    required this.selectedIndex,
    required this.companyName,
    required this.overdueCount,
    required this.onToggleExpand,
    required this.onSelect,
    required this.onQuickAdd,
  });

  final bool expanded;
  final int selectedIndex;
  final String companyName;
  final int overdueCount;
  final VoidCallback onToggleExpand;
  final ValueChanged<int> onSelect;
  final VoidCallback onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final items = <(IconData, IconData, String, String, int)>[
      (
        Icons.today_outlined,
        Icons.today_rounded,
        'Today',
        'Ctrl+1',
        overdueCount,
      ),
      (
        Icons.view_kanban_outlined,
        Icons.view_kanban_rounded,
        'Pipeline',
        'Ctrl+2',
        0,
      ),
      (
        Icons.account_balance_wallet_outlined,
        Icons.account_balance_wallet_rounded,
        'Payments',
        'Ctrl+3',
        0,
      ),
      (
        Icons.assessment_outlined,
        Icons.assessment_rounded,
        'Reports',
        'Ctrl+4',
        0,
      ),
      (
        Icons.settings_outlined,
        Icons.settings_rounded,
        'Settings',
        'Ctrl+5',
        0,
      ),
    ];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      width: expanded ? 236 : 74,
      color: p.surface,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final showExpanded = expanded && constraints.maxWidth >= 190;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 58,
                padding: EdgeInsets.symmetric(
                  horizontal: showExpanded ? 14 : 10,
                ),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: p.border)),
                ),
                child: Row(
                  children: [
                    if (showExpanded) ...[
                      Expanded(child: BrandHeader(companyName: companyName)),
                      IconButton(
                        tooltip: 'Collapse sidebar',
                        visualDensity: VisualDensity.compact,
                        onPressed: onToggleExpand,
                        icon: const Icon(Icons.chevron_left_rounded, size: 20),
                      ),
                    ] else ...[
                      Expanded(
                        child: IconButton(
                          tooltip: expanded
                              ? 'Collapse sidebar'
                              : 'Expand sidebar',
                          onPressed: onToggleExpand,
                          icon: const CrmLogoMark(size: 28),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  showExpanded ? 12 : 10,
                  14,
                  showExpanded ? 12 : 10,
                  10,
                ),
                child: showExpanded
                    ? FilledButton.icon(
                        onPressed: onQuickAdd,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text(
                          'Quick Inquiry',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(42),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      )
                    : Tooltip(
                        message: 'Quick Inquiry (Ctrl+N)',
                        child: IconButton.filled(
                          onPressed: onQuickAdd,
                          icon: const Icon(Icons.add_rounded),
                        ),
                      ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.symmetric(
                    horizontal: showExpanded ? 10 : 8,
                  ),
                  children: [
                    for (var i = 0; i < items.length; i++) ...[
                      _SidebarTile(
                        expanded: showExpanded,
                        selected: selectedIndex == i,
                        icon: selectedIndex == i ? items[i].$2 : items[i].$1,
                        label: items[i].$3,
                        shortcut: items[i].$4,
                        badge: items[i].$5,
                        onTap: () => onSelect(i),
                      ),
                      const SizedBox(height: 4),
                    ],
                  ],
                ),
              ),
              if (showExpanded)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
                  child: Text(
                    'Ctrl+N New · Ctrl+K Search · F5 Sync',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: p.muted),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  const _SidebarTile({
    required this.expanded,
    required this.selected,
    required this.icon,
    required this.label,
    required this.shortcut,
    required this.badge,
    required this.onTap,
  });

  final bool expanded;
  final bool selected;
  final IconData icon;
  final String label;
  final String shortcut;
  final int badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = selected ? p.accent : p.muted;
    final bg = selected ? p.accentSoft : Colors.transparent;

    final iconWidget = Badge(
      isLabelVisible: badge > 0,
      label: Text('$badge'),
      child: Icon(icon, size: 20, color: fg),
    );

    return Tooltip(
      message: expanded ? shortcut : '$label ($shortcut)',
      waitDuration: const Duration(milliseconds: 500),
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          hoverColor: p.surfaceSoft,
          mouseCursor: SystemMouseCursors.click,
          child: Container(
            height: 42,
            padding: EdgeInsets.symmetric(horizontal: expanded ? 12 : 0),
            alignment: expanded ? Alignment.centerLeft : Alignment.center,
            child: expanded
                ? Row(
                    children: [
                      iconWidget,
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w600,
                            color: selected ? p.text : p.muted,
                          ),
                        ),
                      ),
                    ],
                  )
                : iconWidget,
          ),
        ),
      ),
    );
  }
}

class _SyncPill extends StatelessWidget {
  const _SyncPill({
    required this.localMode,
    required this.syncing,
    required this.pendingCount,
    required this.hasError,
    required this.onTap,
  });

  final bool localMode;
  final bool syncing;
  final int pendingCount;
  final bool hasError;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    String label;
    Color fg;
    Color bg;
    IconData icon;

    if (localMode) {
      label = 'Offline';
      fg = p.muted;
      bg = p.surfaceSoft;
      icon = Icons.offline_pin_outlined;
    } else if (syncing) {
      label = 'Syncing';
      fg = p.accent;
      bg = p.accentSoft;
      icon = Icons.sync_rounded;
    } else if (hasError) {
      label = 'Retry';
      fg = p.warn;
      bg = p.warnSoft;
      icon = Icons.sync_problem_rounded;
    } else if (pendingCount > 0) {
      label = '$pendingCount queued';
      fg = p.warn;
      bg = p.warnSoft;
      icon = Icons.cloud_upload_outlined;
    } else {
      label = 'Synced';
      fg = p.success;
      bg = p.successSoft;
      icon = Icons.cloud_done_outlined;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      mouseCursor: SystemMouseCursors.click,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: p.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
