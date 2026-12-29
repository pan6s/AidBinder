import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter/foundation.dart';

class Vault {
  static final ValueNotifier<List<Map<String, dynamic>>> profiles =
      ValueNotifier<List<Map<String, dynamic>>>([]);
  static const _kKeyName = 'aidbinder_key';
  static const _kBoxName = 'vault';

  static const _secure = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: false),
  );
  static final _auth = LocalAuthentication();

  static Box? _box;

  static bool get isOpen => _box?.isOpen ?? false;

  static Box _requireOpenBox() {
    final box = _box;
    if (box == null || !box.isOpen) {
      throw StateError('Vault is not open');
    }
    return box;
  }

  static List<String> _readStringList(dynamic raw) {
    if (raw is! Iterable) return <String>[];
    return raw.where((e) => e != null).map((e) => e.toString()).toList();
  }

  static List<Map<String, String>> _readMedications(dynamic raw) {
    if (raw is! Iterable) return <Map<String, String>>[];
    return raw
        .whereType<Map>()
        .map(
          (m) => m.map(
            (k, v) =>
                MapEntry<String, String>(k.toString(), v?.toString() ?? ''),
          ),
        )
        .toList();
  }

  /// Call once in main() before runApp().
  static Future<void> openVault() async {
    if (isOpen) return;
    await Hive.initFlutter();

    String? encoded = await _secure.read(key: _kKeyName);
    if (encoded == null || encoded.isEmpty) {
      final newKey = Hive.generateSecureKey();
      encoded = base64UrlEncode(newKey);
      await _secure.write(key: _kKeyName, value: encoded);
    }

    final Uint8List key;
    try {
      key = base64Url.decode(encoded);
    } catch (_) {
      throw const FormatException('Stored vault encryption key is invalid');
    }
    if (key.length != 32) {
      throw const FormatException(
        'Stored vault encryption key must be 32 bytes',
      );
    }

    _box = await Hive.openBox(_kBoxName, encryptionCipher: HiveAesCipher(key));
    notify();
  }

  /// Read all saved raw maps with their Hive key injected as 'id'.
  static List<Map<String, dynamic>> readAll() {
    final box = _box;
    if (box == null || !box.isOpen) {
      return <Map<String, dynamic>>[];
    }
    return box.toMap().entries.where((e) => e.value is Map).map((e) {
      final raw = Map<String, dynamic>.from(e.value as Map);
      return <String, dynamic>{
        ...raw,
        'id': e.key.toString(),
        'Allergies': _readStringList(raw['Allergies']),
        'Medications': _readMedications(raw['Medications']),
      };
    }).toList();
  }

  /// Insert or update a record by id.
  static Future<void> upsert(String id, Map<String, dynamic> data) async {
    final box = _requireOpenBox();
    await box.put(id, <String, dynamic>{...data, 'id': id});
    notify();
  }

  static void notify() {
    profiles.value = readAll();
  }

  /// Delete a single record by id.
  static Future<void> remove(String id) async {
    final box = _requireOpenBox();
    await box.delete(id);
    notify();
  }

  /// Erase all records in the box (keeps the encryption key).
  static Future<void> wipe() async {
    final box = _requireOpenBox();
    await box.clear();
    notify();
  }

  /// Biometric / device PIN gate for Edit & Wipe actions. Fail-closed.
  static Future<bool> unlockEdit() async {
    try {
      final supported = await _auth.isDeviceSupported();
      if (!supported) return false;

      return await _auth.authenticate(
        localizedReason: 'Unlock to edit profile',
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
    } catch (_) {
      return false;
    }
  }

  static Future<bool> WipeAuth() async {
    try {
      final supported = await _auth.isDeviceSupported();
      if (!supported) return false;

      return await _auth.authenticate(
        localizedReason: 'Verify to Edit',
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
    } catch (_) {
      return false;
    }
  }
}
