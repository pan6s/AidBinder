import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:ota_update/ota_update.dart';
import 'package:package_info_plus/package_info_plus.dart';

String download_url = '';

class OTa {
  Future<bool> AlertPopup() async {
    try {
      final info = await PackageInfo.fromPlatform();
      final res = await http
          .get(
            Uri.parse(_apiUrl),
            headers: const {
              'Accept': 'application/vnd.github+json',
              'User-Agent': 'AidBinder',
              'X-GitHub-Api-Version': '2026-03-10',
            },
          )
          .timeout(const Duration(seconds: 8));
      final data = jsonDecode(res.body);
      if (res.statusCode != 200 || data is! Map) {
        return false;
      } else {
        final latestTag = (data['tag_name'] ?? '').toString();
        final rawAssets = data['assets'];
        if (rawAssets is! List) {
          return false;
        }

        Map? apkAsset;
        for (final asset in rawAssets) {
          if (asset is Map &&
              (asset['name'] ?? '').toString().toLowerCase().endsWith('.apk')) {
            apkAsset = asset;
            break;
          }
        }

        final apkUrl = (apkAsset?['browser_download_url'] ?? '').toString();
        download_url = apkUrl;
        final apkUri = Uri.tryParse(apkUrl);
        final validApkUrl =
            apkUri != null &&
            apkUri.scheme == 'https' &&
            apkUri.host.isNotEmpty;

        if (!validApkUrl || !isNewerVersion(latestTag, info.version)) {
          return false;
        }
        return true;
      }
    } catch (_) {
      return false;
    }
  }

  static const String _apiUrl =
      'https://api.github.com/repos/pan6s/aidbinder_test/releases/latest';

  bool _isConfiguredApiUrl(String rawUrl) {
    final uri = Uri.tryParse(rawUrl);
    return uri != null &&
        uri.scheme == 'https' &&
        uri.host == 'api.github.com' &&
        uri.path.startsWith('/repos/');
  }

  Stream<OtaEvent> updateService() async* {
    if (!_isConfiguredApiUrl(_apiUrl)) {
      yield OtaEvent(OtaStatus.INTERNAL_ERROR, 'Starting');
      return;
    }

    try {
      final info = await PackageInfo.fromPlatform();
      final res = await http
          .get(
            Uri.parse(_apiUrl),
            headers: const {
              'Accept': 'application/vnd.github+json',
              'User-Agent': 'AidBinder',
              'X-GitHub-Api-Version': '2026-03-10',
            },
          )
          .timeout(const Duration(seconds: 8));

      if (res.statusCode != 200) {
        yield OtaEvent(OtaStatus.INTERNAL_ERROR, 'Ready');
        return;
      }

      final data = jsonDecode(res.body);
      if (data is! Map) {
        yield OtaEvent(OtaStatus.INTERNAL_ERROR, 'Ready');
        return;
      }

      final latestTag = (data['tag_name'] ?? '').toString();
      final rawAssets = data['assets'];
      if (rawAssets is! List) {
        yield OtaEvent(OtaStatus.INTERNAL_ERROR, 'Ready');
        return;
      }

      Map? apkAsset;
      for (final asset in rawAssets) {
        if (asset is Map &&
            (asset['name'] ?? '').toString().toLowerCase().endsWith('.apk')) {
          apkAsset = asset;
          break;
        }
      }

      final apkUrl = (apkAsset?['browser_download_url'] ?? '').toString();
      final apkUri = Uri.tryParse(apkUrl);
      final validApkUrl =
          apkUri != null && apkUri.scheme == 'https' && apkUri.host.isNotEmpty;

      if (!validApkUrl || !isNewerVersion(latestTag, info.version)) {
        yield OtaEvent(OtaStatus.INTERNAL_ERROR, 'Up to date');
        return;
      }

      yield* OtaUpdate().execute(apkUrl, destinationFilename: 'update.apk');
    } catch (_) {
      yield OtaEvent(OtaStatus.INTERNAL_ERROR, 'Ready');
    }
  }

  List<int> _parseVersion(String raw) {
    final cleaned = raw
        .trim()
        .replaceFirst(RegExp(r'^[vV]'), '')
        .split('+')
        .first
        .split('-')
        .first;
    final parts = cleaned.split('.');
    return List<int>.generate(
      3,
      (i) => i < parts.length ? (int.tryParse(parts[i]) ?? 0) : 0,
    );
  }

  bool isNewerVersion(String latest, String current) {
    final a = _parseVersion(latest);
    final b = _parseVersion(current);
    for (var i = 0; i < 3; i++) {
      if (a[i] != b[i]) return a[i] > b[i];
    }
    return false;
  }
}
