import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/crm_models.dart';
import '../../domain/utils/contact_utils.dart';
import '../../domain/utils/date_utils.dart';
import '../../services/app_lock_service.dart';
import '../../services/desktop_shell_service.dart';
import '../../services/notification_service.dart';
import '../../state/crm_controller.dart';
import '../widgets/crm_widgets.dart';
import '../widgets/update_dialog.dart';
import 'trash_screen.dart';

class SettingsTab extends StatefulWidget {
  const SettingsTab({super.key, required this.controller});
  final CrmController controller;

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  final _companyCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _gstinCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _bankCtrl = TextEditingController();

  bool _dirty = false;
  bool _savingProfile = false;
  bool _checkingUpdates = false;
  String _updateStatusMsg = '';
  DateTime? _loadedUpdatedAt;

  AppLockConfig? _lockConfig;
  bool _bioSupported = false;

  @override
  void initState() {
    super.initState();
    _loadProfileIntoFields();
    _refreshSecurityState();
  }

  @override
  void didUpdateWidget(covariant SettingsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_dirty && widget.controller.profile.updatedAt != _loadedUpdatedAt) {
      _loadProfileIntoFields();
    }
  }

  void _loadProfileIntoFields() {
    final prof = widget.controller.profile;
    _loadedUpdatedAt = prof.updatedAt;
    _companyCtrl.text = prof.companyName == 'CRM TOOL' ? '' : prof.companyName;
    _phoneCtrl.text = prof.businessPhone;
    _gstinCtrl.text = prof.gstin;
    _addressCtrl.text = prof.businessAddress;
    _bankCtrl.text = prof.bankUpiDetails;
    _dirty = false;
  }

  Future<void> _refreshSecurityState() async {
    final cfg = await widget.controller.appLock.getConfig(
      widget.controller.userId,
    );
    final bio = await widget.controller.appLock.canUseBiometrics();
    if (mounted) {
      setState(() {
        _lockConfig = cfg;
        _bioSupported = bio;
      });
    }
  }

  @override
  void dispose() {
    _companyCtrl.dispose();
    _phoneCtrl.dispose();
    _gstinCtrl.dispose();
    _addressCtrl.dispose();
    _bankCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveCompanyProfile() async {
    setState(() => _savingProfile = true);
    try {
      final current = widget.controller.profile;
      await widget.controller.updateWorkspaceProfile(
        current.copyWith(
          companyName: _companyCtrl.text.trim().isEmpty
              ? 'CRM TOOL'
              : _companyCtrl.text.trim(),
          businessPhone: _phoneCtrl.text.trim(),
          gstin: _gstinCtrl.text.trim().toUpperCase(),
          businessAddress: _addressCtrl.text.trim(),
          bankUpiDetails: _bankCtrl.text.trim(),
        ),
      );
      if (mounted) {
        setState(() => _dirty = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Company branding saved for header & PDF statements.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _savingProfile = false);
    }
  }

  Future<void> _pickScheduleTime(
    String current,
    ValueChanged<String> onSelected,
  ) async {
    final parts = current.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 9,
      minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null) {
      final formatted =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      onSelected(formatted);
    }
  }

  Future<void> _updateSchedule(ReminderSchedule next) async {
    await widget.controller.updatePreferences(
      widget.controller.preferences.copyWith(schedule: next),
    );
  }

  Future<void> _sendTestNotification() async {
    try {
      await NotificationService.instance.showTestNotification(
        widget.controller.profile.displayName,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Test reminder notification sent.')),
        );
      }
    } on FormatException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Notification unavailable: $e')));
      }
    }
  }

  Future<void> _showSetPinDialog() async {
    final pinCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    var error = '';

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: Text(
            _lockConfig == null ? 'Enable App Lock PIN' : 'Change App Lock PIN',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: pinCtrl,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 6,
                decoration: const InputDecoration(
                  labelText: 'Enter 4–6 digit PIN',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: confirmCtrl,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 6,
                decoration: const InputDecoration(
                  labelText: 'Confirm PIN',
                  counterText: '',
                ),
              ),
              if (error.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  error,
                  style: TextStyle(color: ctx.palette.danger, fontSize: 12.5),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final pin = pinCtrl.text.trim();
                if (!AppLockService.isValidPin(pin)) {
                  setDialog(() => error = 'Enter a 4 to 6 digit numeric PIN.');
                  return;
                }
                if (pin != confirmCtrl.text.trim()) {
                  setDialog(() => error = 'PIN entries do not match.');
                  return;
                }
                await widget.controller.appLock.enablePin(
                  accountId: widget.controller.userId,
                  pin: pin,
                  timeoutMinutes: _lockConfig?.timeoutMinutes ?? 5,
                  biometricEnabled: _lockConfig?.biometricEnabled ?? false,
                );
                if (ctx.mounted) Navigator.pop(ctx, true);
              },
              child: const Text('Save PIN'),
            ),
          ],
        ),
      ),
    );

    pinCtrl.dispose();
    confirmCtrl.dispose();
    if (saved == true) {
      await _refreshSecurityState();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('App Lock PIN saved securely on device.'),
          ),
        );
      }
    }
  }

  Future<void> _checkUpdates() async {
    setState(() {
      _checkingUpdates = true;
      _updateStatusMsg = '';
    });
    try {
      final result = await widget.controller.checkUpdatesManual();
      if (mounted) {
        setState(() {
          _updateStatusMsg = result.updateAvailable
              ? 'Update v${result.latestVersion} available!'
              : 'You are on the latest version (v${result.currentVersion}).';
        });
      }
    } on FormatException catch (e) {
      if (mounted) setState(() => _updateStatusMsg = e.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _updateStatusMsg = 'Check failed. Try again when online.',
        );
      }
    } finally {
      if (mounted) setState(() => _checkingUpdates = false);
    }
  }

  void _showPrivacyPolicySheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Privacy & Data Safety',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Text(
              '• Client contacts, deals, notes, and payment records belong strictly to your authenticated workspace.\n'
              '• Local data stays stored on-device via SQLite; App Lock PIN hashes and session credentials use OS-protected secure storage.\n'
              '• Automatic OS cloud backup (allowBackup) is disabled to protect customer PII.\n'
              '• You may export a full JSON/CSV backup or permanently delete your account and cloud workspace at any time from Settings.',
              style: TextStyle(
                fontSize: 13.5,
                height: 1.5,
                color: ctx.palette.muted,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  final url = ContactUtils.secureHttpsUrl(
                    AppConfig.privacyPolicyUrl,
                  );
                  if (url != null) {
                    launchExternalSafely(ctx, Uri.parse(url));
                  }
                },
                child: const Text('Open Full Online Privacy Notice'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteAccount() async {
    final confirmCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Workspace & Account?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.controller.localMode
                  ? 'This permanently wipes all local clients, deals, and payment records on this device.'
                  : widget.controller.backendKind.name == 'harvaShared'
                  ? 'This wipes cached local data on this phone and signs you out. Shared workspace cloud data remains untouched.'
                  : 'This permanently deletes your cloud workspace, clients, deals, payment history, and account.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: confirmCtrl,
              decoration: const InputDecoration(
                labelText: 'Type DELETE to confirm',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: ctx.palette.danger),
            onPressed: () {
              if (confirmCtrl.text.trim().toUpperCase() == 'DELETE') {
                Navigator.pop(ctx, true);
              }
            },
            child: const Text('Delete Forever'),
          ),
        ],
      ),
    );
    confirmCtrl.dispose();

    if (ok == true) {
      await widget.controller.deleteAccountAndWipe();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = context.palette;
    final prefs = c.preferences;
    final sched = prefs.schedule;
    final upd = c.updateResult;

    final isWide = MediaQuery.sizeOf(context).width >= 1000;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: isWide ? 960 : double.infinity),
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            isWide ? 24 : 16,
            12,
            isWide ? 24 : 16,
            36,
          ),
          children: [
            const Text(
              'Settings',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            Text(
              c.localMode ? 'Local Offline Workspace' : c.userEmail,
              style: TextStyle(fontSize: 13, color: p.muted),
            ),
            const SizedBox(height: 14),

            // 1. Company Setup
            _SectionCard(
              title: 'COMPANY SETUP',
              child: Column(
                children: [
                  TextField(
                    controller: _companyCtrl,
                    onChanged: (_) => setState(() => _dirty = true),
                    decoration: const InputDecoration(
                      labelText: 'Company / Business Name',
                      hintText: 'Displays in top-left header & PDFs',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          onChanged: (_) => setState(() => _dirty = true),
                          decoration: const InputDecoration(
                            labelText: 'Business Phone',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _gstinCtrl,
                          textCapitalization: TextCapitalization.characters,
                          onChanged: (_) => setState(() => _dirty = true),
                          decoration: const InputDecoration(
                            labelText: 'GSTIN (Optional)',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _addressCtrl,
                    maxLines: 2,
                    onChanged: (_) => setState(() => _dirty = true),
                    decoration: const InputDecoration(
                      labelText: 'Business Address',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _bankCtrl,
                    maxLines: 2,
                    onChanged: (_) => setState(() => _dirty = true),
                    decoration: const InputDecoration(
                      labelText: 'Bank / UPI Payment Details',
                      hintText: 'Printed cleanly on statement PDF footer',
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: (!_dirty || _savingProfile)
                          ? null
                          : _saveCompanyProfile,
                      child: Text(
                        _savingProfile
                            ? 'Saving...'
                            : (_dirty ? 'Save Company Profile' : 'Saved'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 2. Appearance
            _SectionCard(
              title: 'APPEARANCE',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<String>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(
                          value: 'system',
                          label: Text('Auto'),
                          icon: Icon(Icons.brightness_auto_outlined, size: 17),
                        ),
                        ButtonSegment(
                          value: 'light',
                          label: Text('Light'),
                          icon: Icon(Icons.light_mode_outlined, size: 17),
                        ),
                        ButtonSegment(
                          value: 'dark',
                          label: Text('Dark'),
                          icon: Icon(Icons.dark_mode_outlined, size: 17),
                        ),
                      ],
                      selected: {prefs.themeMode},
                      onSelectionChanged: (sel) {
                        c.updatePreferences(
                          prefs.copyWith(themeMode: sel.first),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Compact Rows',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      'Fit more deals on screen with tighter padding',
                      style: TextStyle(fontSize: 12, color: p.muted),
                    ),
                    value: prefs.compactMode,
                    onChanged: (v) =>
                        c.updatePreferences(prefs.copyWith(compactMode: v)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 3. 3x Daily Notification Schedule
            _SectionCard(
              title: '3X DAILY FOLLOW-UP ALERTS',
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Enable Smart Notifications',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      'Auto-clears deals once Marked Done, Rescheduled, or Closed',
                      style: TextStyle(fontSize: 12, color: p.muted),
                    ),
                    value: sched.enabled,
                    onChanged: (v) =>
                        _updateSchedule(sched.copyWith(enabled: v)),
                  ),
                  if (sched.enabled) ...[
                    const Divider(height: 16),
                    _SlotRow(
                      label: 'Morning Digest',
                      enabled: sched.morningEnabled,
                      time: sched.morningTime,
                      onToggle: (v) =>
                          _updateSchedule(sched.copyWith(morningEnabled: v)),
                      onPickTime: () => _pickScheduleTime(
                        sched.morningTime,
                        (t) => _updateSchedule(sched.copyWith(morningTime: t)),
                      ),
                    ),
                    _SlotRow(
                      label: 'Afternoon Digest',
                      enabled: sched.afternoonEnabled,
                      time: sched.afternoonTime,
                      onToggle: (v) =>
                          _updateSchedule(sched.copyWith(afternoonEnabled: v)),
                      onPickTime: () => _pickScheduleTime(
                        sched.afternoonTime,
                        (t) =>
                            _updateSchedule(sched.copyWith(afternoonTime: t)),
                      ),
                    ),
                    _SlotRow(
                      label: 'Evening Wrap-Up',
                      enabled: sched.eveningEnabled,
                      time: sched.eveningTime,
                      onToggle: (v) =>
                          _updateSchedule(sched.copyWith(eveningEnabled: v)),
                      onPickTime: () => _pickScheduleTime(
                        sched.eveningTime,
                        (t) => _updateSchedule(sched.copyWith(eveningTime: t)),
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _sendTestNotification,
                      icon: const Icon(
                        Icons.notifications_active_outlined,
                        size: 18,
                      ),
                      label: const Text('Send Test Notification'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 4. Security & Data
            _SectionCard(
              title: 'SECURITY & DATA SAFETY',
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.lock_outline_rounded),
                    title: const Text(
                      'App Lock PIN',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      _lockConfig == null
                          ? 'Off'
                          : 'Protected (${_lockConfig!.timeoutMinutes == 0 ? 'Immediate' : '${_lockConfig!.timeoutMinutes}m timeout'})',
                    ),
                    trailing: TextButton(
                      onPressed: _showSetPinDialog,
                      child: Text(_lockConfig == null ? 'Enable' : 'Change'),
                    ),
                  ),
                  if (_lockConfig != null) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          const Text(
                            'Lock timeout:',
                            style: TextStyle(fontSize: 13),
                          ),
                          const Spacer(),
                          DropdownButton<int>(
                            value: _lockConfig!.timeoutMinutes,
                            underline: const SizedBox.shrink(),
                            items: const [
                              DropdownMenuItem(
                                value: 0,
                                child: Text('Immediate'),
                              ),
                              DropdownMenuItem(
                                value: 5,
                                child: Text('After 5 min'),
                              ),
                              DropdownMenuItem(
                                value: 15,
                                child: Text('After 15 min'),
                              ),
                            ],
                            onChanged: (val) async {
                              if (val == null) return;
                              await c.appLock.updateOptions(
                                accountId: c.userId,
                                timeoutMinutes: val,
                              );
                              await _refreshSecurityState();
                            },
                          ),
                        ],
                      ),
                    ),
                    if (_bioSupported)
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Biometric Unlock (Fingerprint / Face)',
                        ),
                        value: _lockConfig!.biometricEnabled,
                        onChanged: (val) async {
                          await c.appLock.updateOptions(
                            accountId: c.userId,
                            biometricEnabled: val,
                          );
                          await _refreshSecurityState();
                        },
                      ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () async {
                          await c.appLock.disable(c.userId);
                          await _refreshSecurityState();
                        },
                        child: Text(
                          'Disable PIN Lock',
                          style: TextStyle(color: p.danger),
                        ),
                      ),
                    ),
                  ],
                  const Divider(height: 16),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.delete_outline_rounded),
                    title: const Text(
                      '30-Day Trash Bin',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(
                      'Restore accidentally removed clients & deals',
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: p.surfaceSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${c.trashCount}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => TrashScreen(controller: c),
                      ),
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: const Text(
                      'Privacy Policy & Data Safety',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    onTap: _showPrivacyPolicySheet,
                  ),
                  if (!c.localMode && c.userEmail.contains('@'))
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.password_outlined),
                      title: const Text(
                        'Reset Password via Email',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      onTap: () async {
                        try {
                          await c.sendPasswordReset(c.userEmail);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Reset link sent to ${c.userEmail}',
                                ),
                              ),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(ContactUtils.friendlyError(e)),
                              ),
                            );
                          }
                        }
                      },
                    ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.logout_rounded, color: p.text),
                    title: Text(
                      c.localMode
                          ? 'Switch Account / Exit Offline Mode'
                          : 'Sign Out',
                    ),
                    onTap: () => c.signOut(),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.delete_forever_outlined,
                      color: p.danger,
                    ),
                    title: Text(
                      'Delete Account & Wipe Data',
                      style: TextStyle(
                        color: p.danger,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onTap: _confirmDeleteAccount,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 5. Windows Desktop Preferences (Windows only)
            if (!kIsWeb && Platform.isWindows) ...[
              _SectionCard(
                title: 'WINDOWS DESKTOP',
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Minimize to System Tray on Close',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        'Keep live sync & follow-up reminders running in the background',
                        style: TextStyle(fontSize: 12, color: p.muted),
                      ),
                      value: DesktopShellService.instance.minimizeToTray,
                      onChanged: (v) async {
                        await DesktopShellService.instance.setMinimizeToTray(v);
                        if (mounted) setState(() {});
                      },
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                DesktopShellService.instance.openDataFolder(),
                            icon: const Icon(
                              Icons.folder_open_rounded,
                              size: 18,
                            ),
                            label: const Text('Open Local Data Folder'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                DesktopShellService.instance.quitCleanly(),
                            icon: Icon(
                              Icons.exit_to_app_rounded,
                              size: 18,
                              color: p.danger,
                            ),
                            label: Text(
                              'Quit App',
                              style: TextStyle(color: p.danger),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],

            // 6. App Updates
            _SectionCard(
              title: 'APP VERSION & UPDATES',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'CRM TOOL v${AppConfig.appVersion}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                        ),
                      ),
                      const Spacer(),
                      OutlinedButton(
                        onPressed: _checkingUpdates ? null : _checkUpdates,
                        child: Text(
                          _checkingUpdates ? 'Checking...' : 'Check Updates',
                        ),
                      ),
                    ],
                  ),
                  if (_updateStatusMsg.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      _updateStatusMsg,
                      style: TextStyle(fontSize: 12.5, color: p.muted),
                    ),
                  ],
                  if (upd != null &&
                      upd.updateAvailable &&
                      upd.actionUrl.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      onPressed: () => showUpdateInstallDialog(
                        context: context,
                        updater: c.updater,
                        update: upd,
                      ),
                      icon: const Icon(Icons.system_update_rounded, size: 18),
                      label: Text('${upd.actionLabel} (v${upd.latestVersion})'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: p.muted,
              ),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _SlotRow extends StatelessWidget {
  const _SlotRow({
    required this.label,
    required this.enabled,
    required this.time,
    required this.onToggle,
    required this.onPickTime,
  });

  final String label;
  final bool enabled;
  final String time;
  final ValueChanged<bool> onToggle;
  final VoidCallback onPickTime;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        TextButton(
          onPressed: enabled ? onPickTime : null,
          child: Text(AppDateUtils.formatTime12(time)),
        ),
        Switch(value: enabled, onChanged: onToggle),
      ],
    );
  }
}
