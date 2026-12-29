import 'package:web/web.dart' as web; // ambil modul web.dart

import 'local_storage.dart'; // ambil modul local_storage.dart

class WebStorageAdapter implements LocalStorageAdapter { // cetakan data WebStorageAdapter
  @override // ubah fungsi bawaan
  Future<String?> read(String key) async { // proses yang menunggu hasil dari server atau perangkat
    try { // coba jalankan proses berikut
      return web.window.localStorage.getItem(key); // kirim hasil baliknya
    } catch (_) { // tangkap pesan gagalnya kalau error
      return null; // kirim hasil baliknya
    }
  }

  @override // ubah fungsi bawaan
  Future<void> write(String key, String value) async { // proses yang menunggu hasil dari server atau perangkat
    try { // coba jalankan proses berikut
      web.window.localStorage.setItem(key, value); // jalankan perintah ini
    } catch (_) {} // tangkap pesan gagalnya kalau error
  }

  @override // ubah fungsi bawaan
  Future<void> delete(String key) async { // proses yang menunggu hasil dari server atau perangkat
    try { // coba jalankan proses berikut
      web.window.localStorage.removeItem(key); // jalankan perintah ini
    } catch (_) {} // tangkap pesan gagalnya kalau error
  }
}

LocalStorageAdapter createPlatformStorage() => WebStorageAdapter(); // jalankan perintah ini
