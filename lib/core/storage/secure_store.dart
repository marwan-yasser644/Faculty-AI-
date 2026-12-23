import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Encrypted storage for the login tokens and the device id.
class SecureStore {
  SecureStore([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  static const _access = 'access_token';
  static const _refresh = 'refresh_token';
  static const _device = 'device_id';

  // Kept in memory so that requests running together always see the same token.
  String? accessToken;
  String? refreshToken;

  Future<String?> _read(String key) async {
    try {
      return await _storage.read(key: key);
    } on PlatformException {
      return null; // Unreadable after a restore to another phone: log in again.
    }
  }

  Future<void> load() async {
    accessToken = await _read(_access);
    refreshToken = await _read(_refresh);
  }

  Future<void> saveTokens(String access, String refresh) async {
    accessToken = access;
    refreshToken = refresh;
    await _storage.write(key: _access, value: access);
    await _storage.write(key: _refresh, value: refresh);
  }

  Future<void> clearTokens() async {
    accessToken = null;
    refreshToken = null;
    await _storage.delete(key: _access);
    await _storage.delete(key: _refresh);
  }

  Future<String>? _deviceId;

  /// A random id, made once. It says nothing about the phone or its owner.
  Future<String> deviceId() => _deviceId ??= _loadDeviceId();

  Future<String> _loadDeviceId() async {
    final saved = await _read(_device);
    if (saved != null && saved.isNotEmpty) return saved;
    final random = Random.secure();
    final id = List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    await _storage.write(key: _device, value: id);
    return id;
  }
}
