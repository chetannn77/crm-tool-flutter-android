import 'dart:convert';

import 'package:http/http.dart' as http;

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
  });

  final bool updateAvailable;
  final String currentVersion;
  final String latestVersion;
  final List<String> changelog;
  final String actionLabel;
  final String actionUrl;
}

class UpdateService {
  UpdateService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static int compareSemver(String a, String b) {
    List<int>? parse(String s) {
      final m = RegExp(r'^v?(\d+)\.(\d+)\.(\d+)').firstMatch(s.trim());
      if (m == null) return null;
      return [int.parse(m.group(1)!), int.parse(m.group(2)!), int.parse(m.group(3)!)];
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

  static UpdateCheckResult evaluateManifest(
    Map<String, dynamic> manifest, {
    String currentVersion = AppConfig.appVersion,
  }) {
    final android = (manifest['android'] is Map)
        ? Map<String, dynamic>.from(manifest['android'] as Map)
        : const <String, dynamic>{};

    final latest = (android['latestVersion'] ?? manifest['latestVersion'] ?? currentVersion)
        .toString()
        .trim();
    final isNewer = compareSemver(latest, currentVersion) > 0;
    final rawChangelog = manifest['changelog'];
    final changelog = rawChangelog is List
        ? rawChangelog.whereType<String>().map((s) => s.trim()).where((s) => s.isNotEmpty).take(5).toList()
        : const <String>[];

    final playUrl = ContactUtils.secureHttpsUrl(
      (android['playStoreUrl'] ?? manifest['playStoreUrl'] ?? '').toString(),
    );
    final apkUrl = ContactUtils.secureHttpsUrl(
      (android['apkUrl'] ?? manifest['apkUrl'] ?? '').toString(),
    );
    final actionUrl = apkUrl ?? playUrl ?? '';
    final defaultLabel = apkUrl != null ? 'Download Update (APK)' : 'Open Play Store';
    final rawLabel = (android['actionLabel'] ?? '').toString().trim();
    final actionLabel = rawLabel.isEmpty ? defaultLabel : rawLabel;

    return UpdateCheckResult(
      updateAvailable: isNewer,
      currentVersion: currentVersion,
      latestVersion: isNewer ? latest : currentVersion,
      changelog: changelog,
      actionLabel: actionLabel,
      actionUrl: actionUrl,
    );
  }

  Future<UpdateCheckResult> checkForUpdates() async {
    final safeManifest = ContactUtils.secureHttpsUrl(AppConfig.updateManifestUrl);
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
    return evaluateManifest(decoded);
  }
}
