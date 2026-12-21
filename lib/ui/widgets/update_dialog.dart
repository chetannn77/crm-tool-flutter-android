import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../services/update_service.dart';
import 'crm_widgets.dart';

Future<void> showUpdateInstallDialog({
  required BuildContext context,
  required UpdateService updater,
  required UpdateCheckResult update,
}) async {
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _UpdateInstallDialog(updater: updater, update: update),
  );
}

enum _UpdatePhase {
  ready,
  downloading,
  verifying,
  installing,
  permissionNeeded,
  error,
}

class _UpdateInstallDialog extends StatefulWidget {
  const _UpdateInstallDialog({required this.updater, required this.update});

  final UpdateService updater;
  final UpdateCheckResult update;

  @override
  State<_UpdateInstallDialog> createState() => _UpdateInstallDialogState();
}

class _UpdateInstallDialogState extends State<_UpdateInstallDialog> {
  _UpdatePhase _phase = _UpdatePhase.ready;
  double? _progress;
  int _received = 0;
  int _total = 0;
  String _message = '';
  File? _downloadedFile;

  bool get _isWindows => !kIsWeb && Platform.isWindows;
  bool get _isAndroid => !kIsWeb && Platform.isAndroid;

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 MB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  String _targetFileName() {
    final uri = Uri.tryParse(widget.update.actionUrl);
    if (uri != null && uri.pathSegments.isNotEmpty) {
      final last = uri.pathSegments.last.trim();
      if (last.endsWith('.apk') || last.endsWith('.exe')) return last;
    }
    return _isWindows
        ? 'CRM-TOOL-Setup-v${widget.update.latestVersion}.exe'
        : 'app-release.apk';
  }

  Future<void> _startDownloadAndInstall() async {
    final url = widget.update.actionUrl;
    if (url.isEmpty) {
      setState(() {
        _phase = _UpdatePhase.error;
        _message = 'No valid HTTPS download link found in update manifest.';
      });
      return;
    }

    setState(() {
      _phase = _UpdatePhase.downloading;
      _progress = 0;
      _received = 0;
      _total = 0;
      _message = 'Downloading v${widget.update.latestVersion}...';
    });

    try {
      final file = _downloadedFile != null && await _downloadedFile!.exists()
          ? _downloadedFile!
          : await widget.updater.downloadUpdateFile(
              url: url,
              fileName: _targetFileName(),
              expectedSha256: widget.update.sha256,
              onProgress: (prog, rec, tot) {
                if (!mounted) return;
                setState(() {
                  _progress = prog;
                  _received = rec;
                  _total = tot;
                  if (tot > 0 &&
                      rec >= tot &&
                      widget.update.sha256.isNotEmpty) {
                    _phase = _UpdatePhase.verifying;
                    _message = 'Verifying SHA-256 checksum...';
                  }
                });
              },
            );
      _downloadedFile = file;

      if (!mounted) return;
      setState(() {
        _phase = _UpdatePhase.installing;
        _message = _isWindows
            ? 'Launching Setup installer and closing app for upgrade...'
            : 'Opening Android installer...';
      });

      if (_isAndroid) {
        final status = await widget.updater.installDownloadedApk(file);
        if (!mounted) return;
        if (status == 'permission_required') {
          setState(() {
            _phase = _UpdatePhase.permissionNeeded;
            _message =
                'Allow "Install unknown apps" for CRM TOOL in Android Settings, then tap Install Now.';
          });
          return;
        }
        if (status != 'started') {
          setState(() {
            _phase = _UpdatePhase.error;
            _message =
                'Could not launch installer automatically. Use Open in Browser instead.';
          });
          return;
        }
        Navigator.of(context).pop();
      } else if (_isWindows) {
        await widget.updater.launchWindowsInstaller(file, exitApp: true);
      } else {
        await launchExternalSafely(context, Uri.parse(url));
        if (mounted) Navigator.of(context).pop();
      }
    } on FormatException catch (e) {
      if (!mounted) return;
      setState(() {
        _downloadedFile = null;
        _phase = _UpdatePhase.error;
        _message = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _phase = _UpdatePhase.error;
        _message = 'Update failed: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final upd = widget.update;
    final busy =
        _phase == _UpdatePhase.downloading ||
        _phase == _UpdatePhase.verifying ||
        _phase == _UpdatePhase.installing;

    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.system_update_rounded, color: p.accent),
          const SizedBox(width: 8),
          Expanded(child: Text('Update to v${upd.latestVersion}')),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Current: v${upd.currentVersion}  →  Latest: v${upd.latestVersion}\n'
              'Your local client data & SQLite database will remain intact.',
              style: TextStyle(fontSize: 13, color: p.muted, height: 1.4),
            ),
            if (upd.changelog.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                "WHAT'S NEW",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: p.muted,
                ),
              ),
              const SizedBox(height: 6),
              for (final item in upd.changelog)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '• ',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Expanded(
                        child: Text(item, style: const TextStyle(fontSize: 13)),
                      ),
                    ],
                  ),
                ),
            ],
            if (_phase != _UpdatePhase.ready) ...[
              const SizedBox(height: 14),
              LinearProgressIndicator(
                value: _phase == _UpdatePhase.downloading ? _progress : null,
              ),
              const SizedBox(height: 8),
              Text(
                _phase == _UpdatePhase.downloading
                    ? (_total > 0
                          ? '${_formatBytes(_received)} / ${_formatBytes(_total)} (${((_progress ?? 0) * 100).round()}%)'
                          : _formatBytes(_received))
                    : _message,
                style: TextStyle(
                  fontSize: 12.5,
                  color: _phase == _UpdatePhase.error ? p.danger : p.muted,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        if (!busy)
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Later'),
          ),
        if (!busy && upd.actionUrl.isNotEmpty)
          TextButton(
            onPressed: () =>
                launchExternalSafely(context, Uri.parse(upd.actionUrl)),
            child: const Text('Open in Browser'),
          ),
        if (_phase == _UpdatePhase.ready || _phase == _UpdatePhase.error)
          FilledButton.icon(
            onPressed: _startDownloadAndInstall,
            icon: const Icon(Icons.download_rounded, size: 18),
            label: Text(
              _phase == _UpdatePhase.error ? 'Retry' : 'Download & Install',
            ),
          ),
        if (_phase == _UpdatePhase.permissionNeeded)
          FilledButton.icon(
            onPressed: _startDownloadAndInstall,
            icon: const Icon(Icons.install_mobile_rounded, size: 18),
            label: const Text('Install Now'),
          ),
      ],
    );
  }
}
