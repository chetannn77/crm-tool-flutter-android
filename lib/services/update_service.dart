import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../core/config/app_config.dart';
import '../domain/utils/contact_utils.dart';

class UpdateCheckResult {
  const UpdateCheckResult({
    required this.updateAvailable,
    required this.currentVersion,
    required this.latestVersion,
    required this.changelog,
    required this.actionLabel,
    required this.actionUrl,
    this.sha256 = '',
    this.portableUrl = '',
    this.platform = 'android',
  });

  final bool updateAvailable;
  final String currentVersion;
  final String latestVersion;
  final List<String> changelog;
  final String actionLabel;
  final String actionUrl;
  final String sha256;
  final String portableUrl;
  final String platform;
}

class UpdateService {
  UpdateService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const MethodChannel _installerChannel = MethodChannel(
    'com.crmtool.app/installer',
  );

  static int compareSemver(String a, String b) {
    List<int>? parse(String s) {
      final m = RegExp(r'^v?(\d+)\.(\d+)\.(\d+)').firstMatch(s.trim());
      if (m == null) return null;
      return [
        int.parse(m.group(1)!),
        int.parse(m.group(2)!),
        int.parse(m.group(3)!),
      ];
    }

    final left = parse(a);
    final right = parse(b);
    if (left == null || right == null) return 0;
    for (var i = 0; i < 3; i++) {
      if (left[i] > right[i]) return 1;
      if (left[i] < right[i]) return -1;
    }
    return 0;
  }

  static bool verifySha256(List<int> bytes, String expectedHex) {
    final expected = expectedHex.trim().toLowerCase();
    if (expected.isEmpty) return true;
    final actual = sha256.convert(bytes).toString().toLowerCase();
    return actual == expected;
  }

  static Future<String> computeFileSha256(File file) async {
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString().toLowerCase();
  }

  static String _detectPlatform() {
    if (!kIsWeb && Platform.isWindows) return 'windows';
    return 'android';
  }

  static UpdateCheckResult evaluateManifest(
    Map<String, dynamic> manifest, {
    String currentVersion = AppConfig.appVersion,
    String? targetPlatform,
  }) {
    final platform = (targetPlatform ?? _detectPlatform()).toLowerCase();
    final rawChangelog = manifest['changelog'];
    final changelog = rawChangelog is List
        ? rawChangelog
              .whereType<String>()
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .take(5)
              .toList()
        : (rawChangelog is String && rawChangelog.trim().isNotEmpty)
        ? rawChangelog
              .split('\n')
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .take(5)
              .toList()
        : const <String>[];

    if (platform == 'windows') {
      final win = (manifest['windows'] is Map)
          ? Map<String, dynamic>.from(manifest['windows'] as Map)
          : const <String, dynamic>{};
      final latest =
          (win['latestVersion'] ??
                  manifest['windowsVersion'] ??
                  manifest['latestVersion'] ??
                  currentVersion)
              .toString()
              .trim();
      final isNewer = compareSemver(latest, currentVersion) > 0;
      final installerUrl = ContactUtils.secureHttpsUrl(
        (win['installerUrl'] ?? win['url'] ?? manifest['windowsUrl'] ?? '')
            .toString(),
      );
      final portableUrl = ContactUtils.secureHttpsUrl(
        (win['portableUrl'] ?? manifest['windowsPortableUrl'] ?? '').toString(),
      );
      final sha = (win['sha256'] ?? manifest['windowsSha256'] ?? '')
          .toString()
          .trim()
          .toLowerCase();
      final actionUrl = installerUrl ?? portableUrl ?? '';
      final rawLabel = (win['actionLabel'] ?? '').toString().trim();
      final actionLabel = rawLabel.isEmpty ? 'Update App (Windows)' : rawLabel;

      return UpdateCheckResult(
        updateAvailable: isNewer,
        currentVersion: currentVersion,
        latestVersion: isNewer ? latest : currentVersion,
        changelog: changelog,
        actionLabel: actionLabel,
        actionUrl: actionUrl,
        sha256: sha,
        portableUrl: portableUrl ?? '',
        platform: 'windows',
      );
    }

    final android = (manifest['android'] is Map)
        ? Map<String, dynamic>.from(manifest['android'] as Map)
        : const <String, dynamic>{};

    final latest =
        (android['latestVersion'] ??
                manifest['latestVersion'] ??
                currentVersion)
            .toString()
            .trim();
    final isNewer = compareSemver(latest, currentVersion) > 0;

    final playUrl = ContactUtils.secureHttpsUrl(
      (android['playStoreUrl'] ?? manifest['playStoreUrl'] ?? '').toString(),
    );
    final apkUrl = ContactUtils.secureHttpsUrl(
      (android['apkUrl'] ?? manifest['apkUrl'] ?? '').toString(),
    );
    final apkSha = (android['apkSha256'] ?? manifest['apkSha256'] ?? '')
        .toString()
        .trim()
        .toLowerCase();
    final actionUrl = apkUrl ?? playUrl ?? '';
    final defaultLabel = apkUrl != null
        ? 'Download Update (APK)'
        : 'Open Play Store';
    final rawLabel = (android['actionLabel'] ?? '').toString().trim();
    final actionLabel = rawLabel.isEmpty ? defaultLabel : rawLabel;

    return UpdateCheckResult(
      updateAvailable: isNewer,
      currentVersion: currentVersion,
      latestVersion: isNewer ? latest : currentVersion,
      changelog: changelog,
      actionLabel: actionLabel,
      actionUrl: actionUrl,
      sha256: apkSha,
      platform: 'android',
    );
  }

  Future<UpdateCheckResult> checkForUpdates({String? targetPlatform}) async {
    final safeManifest = ContactUtils.secureHttpsUrl(
      AppConfig.updateManifestUrl,
    );
    if (safeManifest == null) {
      throw const FormatException('Update endpoint is not configured.');
    }
    final uri = Uri.parse(safeManifest).replace(
      queryParameters: {'t': DateTime.now().millisecondsSinceEpoch.toString()},
    );
    final response = await _client.get(uri).timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) {
      throw const FormatException('Could not check for updates right now.');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid update manifest format.');
    }
    return evaluateManifest(decoded, targetPlatform: targetPlatform);
  }

  Future<File> downloadUpdateFile({
    required String url,
    required String fileName,
    String expectedSha256 = '',
    Directory? targetDirectory,
    void Function(double? progress, int received, int total)? onProgress,
  }) async {
    final safeUrl = ContactUtils.secureHttpsUrl(url);
    if (safeUrl == null) {
      throw const FormatException('Update download link must use HTTPS.');
    }

    final dir =
        targetDirectory ??
        Directory(p.join((await getTemporaryDirectory()).path, 'updates'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    final safeName = p
        .basename(fileName)
        .replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final file = File(p.join(dir.path, safeName));
    if (await file.exists()) {
      await file.delete();
    }

    final request = http.Request('GET', Uri.parse(safeUrl));
    final streamed = await _client
        .send(request)
        .timeout(const Duration(seconds: 30));
    if (streamed.statusCode != 200) {
      throw FormatException(
        'Update server returned HTTP ${streamed.statusCode}. Try again later.',
      );
    }

    final total = streamed.contentLength ?? 0;
    var received = 0;
    final sink = file.openWrite();
    try {
      await for (final chunk in streamed.stream) {
        sink.add(chunk);
        received += chunk.length;
        onProgress?.call(
          total > 0 ? (received / total).clamp(0.0, 1.0) : null,
          received,
          total,
        );
      }
      await sink.flush();
    } catch (_) {
      await sink.close();
      if (await file.exists()) await file.delete();
      rethrow;
    } finally {
      await sink.close();
    }

    if (expectedSha256.trim().isNotEmpty) {
      final actual = await computeFileSha256(file);
      if (actual != expectedSha256.trim().toLowerCase()) {
        if (await file.exists()) await file.delete();
        throw const FormatException(
          'Downloaded update failed integrity check (SHA-256 mismatch).',
        );
      }
    }

    return file;
  }

  /// Triggers native Android package installer via FileProvider MethodChannel.
  /// Returns `'started'`, `'permission_required'`, or `'failed'`.
  Future<String> installDownloadedApk(File file) async {
    if (kIsWeb || !Platform.isAndroid) return 'unsupported';
    try {
      final result = await _installerChannel.invokeMethod<String>(
        'installApk',
        {'path': file.path},
      );
      return result ?? 'failed';
    } on PlatformException {
      return 'failed';
    } catch (_) {
      return 'failed';
    }
  }

  /// Launches the Windows Inno Setup installer detached and optionally exits
  /// the current process so binaries unlock cleanly for in-place upgrade.
  Future<void> launchWindowsInstaller(File file, {bool exitApp = true}) async {
    if (kIsWeb || !Platform.isWindows) return;
    if (!await file.exists()) {
      throw const FormatException('Downloaded installer file was not found.');
    }
    await Process.start(file.path, const [
      '/CLOSEAPPLICATIONS',
      '/RESTARTAPPLICATIONS',
    ], mode: ProcessStartMode.detached);
    if (exitApp) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      exit(0);
    }
  }
}
