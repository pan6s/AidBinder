import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:local_auth/local_auth.dart';

class Vault {
  static const _kKeyName = 'aidbinder_key';
  static const _kBoxName = 'vault';

  static const _secure = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: false),
  );
  static final _auth = LocalAuthentication();

  static late Box _box;

  /// Call once in main() before runApp().
  static Future<void> openVault() async {
    await Hive.initFlutter();

    String? encoded = await _secure.read(key: _kKeyName);
    if (encoded == null) {
      final newKey = Hive.generateSecureKey();
      encoded = base64UrlEncode(newKey);
      await _secure.write(key: _kKeyName, value: encoded);
    }

    final key = base64Url.decode(encoded);
    _box = await Hive.openBox(_kBoxName, encryptionCipher: HiveAesCipher(key));
  }

  /// Read all saved raw maps with their Hive key injected as 'id'.
  static List<Map<String, dynamic>> readAll() {
    return _box.toMap().entries
        .where((e) => e.value is Map)
        .map(
          (e) => <String, dynamic>{
            ...Map<String, dynamic>.from(e.value as Map),
            'id': e.key.toString(),
          },
        )
        .toList();
  }

  /// Insert or update a record by id.
  static Future<void> upsert(String id, Map<String, dynamic> data) async {
    await _box.put(id, data);
  }

  /// Delete a single record by id.
  static Future<void> remove(String id) async {
    await _box.delete(id);
  }

  /// Erase all records in the box (keeps the encryption key).
  static Future<void> wipe() async {
    await _box.clear();
  }

  /// Biometric / device PIN gate for Edit & Wipe actions. Fail-closed.
  static Future<bool> unlockEdit() async {
    try {
      final supported = await _auth.isDeviceSupported();
      if (!supported) return false;

      return await _auth.authenticate(
        localizedReason: 'Unlock to edit emergency profiles',
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
    } catch (_) {
      return false;
    }
  }
}
