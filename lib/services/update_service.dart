import 'dart:convert';
import 'dart:io';
import '../config/app_config.dart';

class UpdateInfo {
  const UpdateInfo({
    required this.tagName,
    required this.version,
    required this.title,
    required this.notes,
    required this.downloadUrl,
    required this.releasePageUrl,
  });

  final String tagName;
  final String version;
  final String title;
  final String notes;
  final String downloadUrl;
  final String releasePageUrl;
}

class UpdateCheckResult {
  const UpdateCheckResult({
    this.update,
    this.errorMessage,
  });

  final UpdateInfo? update;
  final String? errorMessage;

  bool get hasUpdate => update != null;
  bool get hasError => errorMessage != null;
}

class UpdateService {
  const UpdateService._();

  static List<int> parseVersionParts(String raw) {
    var normalized = raw.trim();
    if (normalized.startsWith('v') || normalized.startsWith('V')) {
      normalized = normalized.substring(1);
    }
    // Drop build metadata (+6) and pre-release suffix (-beta.1).
    normalized = normalized.split('+').first.split('-').first;
    final segments = normalized.split('.');
    return List<int>.generate(
      3,
      (index) =>
          index < segments.length ? (int.tryParse(segments[index]) ?? 0) : 0,
    );
  }

  static bool isNewerVersion(String candidate, String current) {
    final c = parseVersionParts(candidate);
    final cur = parseVersionParts(current);
    for (var i = 0; i < 3; i++) {
      if (c[i] != cur[i]) return c[i] > cur[i];
    }
    return false;
  }

  /// Parses a GitHub Releases `/latest` JSON payload and returns [UpdateInfo]
  /// only when the release tag is strictly newer than [currentVersion].
  static UpdateInfo? parseLatestReleaseJson(
    String jsonBody, {
    String currentVersion = AppConfig.appVersion,
  }) {
    final decoded = jsonDecode(jsonBody);
    if (decoded is! Map<String, dynamic>) return null;

    final tagName = (decoded['tag_name'] as String? ?? '').trim();
    if (tagName.isEmpty) return null;

    final cleanVersion = tagName.replaceFirst(RegExp(r'^[vV]'), '');
    if (!isNewerVersion(cleanVersion, currentVersion)) return null;

    final releasePageUrl = (decoded['html_url'] as String? ?? '').trim().isNotEmpty
        ? (decoded['html_url'] as String).trim()
        : AppConfig.releasesPageUrl;

    String downloadUrl = releasePageUrl;
    final assets = decoded['assets'];
    if (assets is List) {
      for (final asset in assets) {
        if (asset is Map<String, dynamic>) {
          final name = (asset['name'] as String? ?? '').toLowerCase();
          final url = (asset['browser_download_url'] as String? ?? '').trim();
          if (name.endsWith('.apk') && url.isNotEmpty) {
            downloadUrl = url;
            break;
          }
        }
      }
    }

    final title = (decoded['name'] as String? ?? '').trim().isNotEmpty
        ? (decoded['name'] as String).trim()
        : 'ZoolFast $tagName';
    final notes = (decoded['body'] as String? ?? '').trim();

    return UpdateInfo(
      tagName: tagName,
      version: cleanVersion,
      title: title,
      notes: notes,
      downloadUrl: downloadUrl,
      releasePageUrl: releasePageUrl,
    );
  }

  static Future<UpdateCheckResult> checkForUpdate({
    String currentVersion = AppConfig.appVersion,
    Duration timeout = const Duration(seconds: 8),
  }) async {
    HttpClient? client;
    try {
      client = HttpClient()..connectionTimeout = timeout;
      final request = await client
          .getUrl(Uri.parse(AppConfig.releasesApiUrl))
          .timeout(timeout);
      request.headers.set(HttpHeaders.acceptHeader, 'application/vnd.github+json');
      request.headers.set(HttpHeaders.userAgentHeader, 'ZoolFast/$currentVersion');
      final response = await request.close().timeout(timeout);
      if (response.statusCode == 404) {
        return const UpdateCheckResult();
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return UpdateCheckResult(
          errorMessage: 'تعذّر التحقق من التحديثات (HTTP ${response.statusCode})',
        );
      }
      final body = await response.transform(utf8.decoder).join().timeout(timeout);
      final update = parseLatestReleaseJson(
        body,
        currentVersion: currentVersion,
      );
      return UpdateCheckResult(update: update);
    } catch (_) {
      return const UpdateCheckResult(
        errorMessage: 'تعذّر الاتصال بخادم التحديثات حالياً',
      );
    } finally {
      client?.close(force: true);
    }
  }
}
