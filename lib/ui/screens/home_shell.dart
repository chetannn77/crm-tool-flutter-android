import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../state/crm_controller.dart';
import '../sheets/quick_add_sheet.dart';
import '../widgets/crm_widgets.dart';
import 'payments_tab.dart';
import 'pipeline_tab.dart';
import 'reports_tab.dart';
import 'settings_tab.dart';
import 'today_tab.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.controller});
  final CrmController controller;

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
              const Text('Your password recovery link is verified. Enter a new password below.'),
              const SizedBox(height: 12),
              TextField(
                controller: pwCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'New password (min 8 chars)'),
              ),
              if (error.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(error, style: TextStyle(color: ctx.palette.danger, fontSize: 12.5)),
              ],
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () async {
                try {
                  await controller.updatePassword(pwCtrl.text);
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
    final p = context.palette;
    final idx = controller.selectedTabIndex;
    final digest = controller.reminderDigest;
    final pendingSync = controller.snapshot?.pendingSyncCount ?? 0;
    final update = controller.updateResult;
    final showUpdateBanner =
        update != null && update.updateAvailable && !controller.updateDismissed;

    final tabs = [
      TodayTab(controller: controller),
      PipelineTab(controller: controller),
      PaymentsTab(controller: controller),
      ReportsTab(controller: controller),
      SettingsTab(controller: controller),
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: BrandHeader(companyName: controller.profile.displayName),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: _SyncPill(
              localMode: controller.localMode,
              syncing: controller.syncing,
              pendingCount: pendingSync,
              hasError: controller.syncError.isNotEmpty,
              onTap: () {
                if (controller.syncError.isNotEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(controller.syncError)),
                  );
                }
                controller.syncNow();
              },
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: p.border),
        ),
      ),
      body: Column(
        children: [
          if (controller.recoveryMode)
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
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                  ),
                  if (update.actionUrl.isNotEmpty)
                    TextButton(
                      onPressed: () => launchExternalSafely(context, Uri.parse(update.actionUrl)),
                      child: Text(update.actionLabel),
                    ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: controller.dismissUpdateBanner,
                  ),
                ],
              ),
            ),
          Expanded(
            child: IndexedStack(index: idx, children: tabs),
          ),
        ],
      ),
      floatingActionButton: (idx == 0 || idx == 1)
          ? FloatingActionButton.extended(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (_) => QuickAddInquirySheet(controller: controller),
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Quick Inquiry', style: TextStyle(fontWeight: FontWeight.w700)),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx,
        onDestinationSelected: controller.setTab,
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
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: fg),
            ),
          ],
        ),
      ),
    );
  }
}
