import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:ota_update/ota_update.dart';
import 'package:package_info_plus/package_info_plus.dart';

class OTa {
  // Replace YOUR_USERNAME and YOUR_REPO with your GitHub details
  static const String _apiUrl = 'https://github.com';

  Stream<OtaEvent> updateService() async* {
    try {
      final info = await PackageInfo.fromPlatform();
      final res = await http
          .get(
            Uri.parse(_apiUrl),
            headers: {'Accept': 'application/vnd.github+json'},
          )
          .timeout(const Duration(seconds: 4));

      if (res.statusCode != 200) {
        yield OtaEvent(OtaStatus.INTERNAL_ERROR, "Ready");
        return;
      }

      final data = jsonDecode(res.body);
      final latestTag = (data['tag_name'] ?? '').toString();
      final apkAsset = (data['assets'] as List? ?? []).firstWhere(
        (a) => (a['name'] ?? '').toString().endsWith('.apk'),
        orElse: () => null,
      );

      final String apkUrl = apkAsset?['browser_download_url'] ?? '';

      if (apkUrl.isEmpty || _toInt(latestTag) <= _toInt(info.version)) {
        yield OtaEvent(OtaStatus.INTERNAL_ERROR, "Up to date");
        return;
      }

      yield* OtaUpdate().execute(apkUrl, destinationFilename: 'update.apk');
    } catch (_) {
      yield OtaEvent(OtaStatus.INTERNAL_ERROR, "Ready");
    }
  }

  int _toInt(String v) {
    final p = v.replaceFirst(RegExp(r'^v'), '').split('.');
    return (int.tryParse(p.elementAtOrNull(0) ?? '0') ?? 0) * 10000 +
        (int.tryParse(p.elementAtOrNull(1) ?? '0') ?? 0) * 100 +
        (int.tryParse(p.elementAtOrNull(2) ?? '0') ?? 0);
  }
}
