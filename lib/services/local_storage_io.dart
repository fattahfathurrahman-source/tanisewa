import 'dart:convert';
import 'dart:io';

import 'local_storage.dart';

class IoFileStorageAdapter implements LocalStorageAdapter {
  File? _resolvedFile;
  final Map<String, String> _fallbackMemory = {};

  Future<File?> _getStoreFile() async {
    if (_resolvedFile != null) return _resolvedFile;
    try {
      final home = Platform.environment['APPDATA'] ??
          Platform.environment['HOME'] ??
          Directory.systemTemp.path;
      final dir = Directory('$home${Platform.pathSeparator}tanisewa_local_db');
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      _resolvedFile = File('${dir.path}${Platform.pathSeparator}tanisewa_state_v2.json');
      return _resolvedFile;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>> _readAll() async {
    final file = await _getStoreFile();
    if (file == null) return Map<String, dynamic>.from(_fallbackMemory);
    try {
      if (!await file.exists()) return {};
      final raw = await file.readAsString();
      if (raw.trim().isEmpty) return {};
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {}
    return {};
  }

  Future<void> _writeAll(Map<String, dynamic> data) async {
    final file = await _getStoreFile();
    if (file == null) return;
    try {
      await file.writeAsString(jsonEncode(data));
    } catch (_) {}
  }

  @override
  Future<String?> read(String key) async {
    final all = await _readAll();
    final val = all[key];
    return val is String ? val : _fallbackMemory[key];
  }

  @override
  Future<void> write(String key, String value) async {
    _fallbackMemory[key] = value;
    final all = await _readAll();
    all[key] = value;
    await _writeAll(all);
  }

  @override
  Future<void> delete(String key) async {
    _fallbackMemory.remove(key);
    final all = await _readAll();
    all.remove(key);
    await _writeAll(all);
  }
}

LocalStorageAdapter createPlatformStorage() => IoFileStorageAdapter();
