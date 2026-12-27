import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class Call {
  /// Opens the Android dialer directly. Returns false if it fails or number is empty.
  static Future<bool> dial(String rawNumber) async {
    final cleaned = _sanitizePhone(rawNumber);
    if (cleaned.isEmpty) return false;

    final uri = Uri(scheme: 'tel', path: cleaned);
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  /// Copies the sanitized number to the clipboard as a fallback.
  static Future<void> copyNumber(String rawNumber) async {
    final cleaned = _sanitizePhone(rawNumber);
    if (cleaned.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: cleaned));
  }

  static String _sanitizePhone(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return '';
    final hasPlus = trimmed.startsWith('+');
    final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return '';
    return hasPlus ? '+$digits' : digits;
  }
}
