// lib/session.dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class Session {
  static const _kTokenKey = 'token';
  static final _storage = const FlutterSecureStorage();

  static Future<void> saveToken(String token) async {
    if (kIsWeb) {
      // On web, use localStorage via dart:html (or just keep in memory)
      // import 'dart:html' as html; then:
      // html.window.localStorage[_kTokenKey] = token;
    } else {
      await _storage.write(key: _kTokenKey, value: token);
    }
  }

  static Future<String?> readToken() async {
    if (kIsWeb) {
      // html.window.localStorage[_kTokenKey];
      return null; // implement if you choose web localStorage
    } else {
      return _storage.read(key: _kTokenKey);
    }
  }
}
