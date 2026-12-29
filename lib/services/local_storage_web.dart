import 'package:web/web.dart' as web; // Import pustaka/modul package:web/web.dart

import 'local_storage.dart'; // Import pustaka/modul local_storage.dart

class WebStorageAdapter implements LocalStorageAdapter { // Definisi class WebStorageAdapter
  @override // Menimpa (override) method bawaan class induk
  Future<String?> read(String key) async { // Fungsi asynchronous yang mengembalikan Future
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      return web.window.localStorage.getItem(key); // Kembalikan hasil widget/nilai dari fungsi ini
    } catch (_) { // Tangani error jika proses di dalam try gagal
      return null; // Kembalikan hasil widget/nilai dari fungsi ini
    }
  }

  @override // Menimpa (override) method bawaan class induk
  Future<void> write(String key, String value) async { // Fungsi asynchronous yang mengembalikan Future
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      web.window.localStorage.setItem(key, value); // Eksekusi pernyataan/properti program
    } catch (_) {} // Tangani error jika proses di dalam try gagal
  }

  @override // Menimpa (override) method bawaan class induk
  Future<void> delete(String key) async { // Fungsi asynchronous yang mengembalikan Future
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      web.window.localStorage.removeItem(key); // Eksekusi pernyataan/properti program
    } catch (_) {} // Tangani error jika proses di dalam try gagal
  }
}

LocalStorageAdapter createPlatformStorage() => WebStorageAdapter(); // Eksekusi pernyataan/properti program
