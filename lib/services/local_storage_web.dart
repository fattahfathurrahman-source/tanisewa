import 'package:web/web.dart' as web;

import 'local_storage.dart';

class WebStorageAdapter implements LocalStorageAdapter {
  @override
  Future<String?> read(String key) async {
    try {
      return web.window.localStorage.getItem(key);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(String key, String value) async {
    try {
      web.window.localStorage.setItem(key, value);
    } catch (_) {}
  }

  @override
  Future<void> delete(String key) async {
    try {
      web.window.localStorage.removeItem(key);
    } catch (_) {}
  }
}

LocalStorageAdapter createPlatformStorage() => WebStorageAdapter();
