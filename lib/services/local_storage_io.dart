import 'dart:convert'; // Import pustaka/modul dart:convert
import 'dart:io'; // Import pustaka/modul dart:io

import 'local_storage.dart'; // Import pustaka/modul local_storage.dart

class IoFileStorageAdapter implements LocalStorageAdapter { // Definisi class IoFileStorageAdapter
  File? _resolvedFile; // Eksekusi pernyataan/properti program
  final Map<String, String> _fallbackMemory = {}; // Inisialisasi nilai _fallbackMemory

  Future<File?> _getStoreFile() async { // Fungsi asynchronous yang mengembalikan Future
    if (_resolvedFile != null) return _resolvedFile; // Pengecekan kondisi percabangan
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      final home = Platform.environment['APPDATA'] ?? // Inisialisasi nilai home
          Platform.environment['HOME'] ?? // Eksekusi pernyataan/properti program
          Directory.systemTemp.path; // Eksekusi pernyataan/properti program
      final dir = Directory('$home${Platform.pathSeparator}tanisewa_local_db'); // Inisialisasi nilai dir
      if (!await dir.exists()) { // Pengecekan kondisi percabangan
        await dir.create(recursive: true); // Tunggu proses asynchronous hingga selesai
      }
      _resolvedFile = File('${dir.path}${Platform.pathSeparator}tanisewa_state_v2.json'); // Eksekusi pernyataan/properti program
      return _resolvedFile; // Kembalikan hasil widget/nilai dari fungsi ini
    } catch (_) { // Tangani error jika proses di dalam try gagal
      return null; // Kembalikan hasil widget/nilai dari fungsi ini
    }
  }

  Future<Map<String, dynamic>> _readAll() async { // Fungsi asynchronous yang mengembalikan Future
    final file = await _getStoreFile(); // Inisialisasi nilai file
    if (file == null) return Map<String, dynamic>.from(_fallbackMemory); // Pengecekan kondisi percabangan
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      if (!await file.exists()) return {}; // Pengecekan kondisi percabangan
      final raw = await file.readAsString(); // Inisialisasi nilai raw
      if (raw.trim().isEmpty) return {}; // Pengecekan kondisi percabangan
      final decoded = jsonDecode(raw); // Inisialisasi nilai decoded
      if (decoded is Map<String, dynamic>) return decoded; // Pengecekan kondisi percabangan
    } catch (_) {} // Tangani error jika proses di dalam try gagal
    return {}; // Kembalikan hasil widget/nilai dari fungsi ini
  }

  Future<void> _writeAll(Map<String, dynamic> data) async { // Fungsi asynchronous yang mengembalikan Future
    final file = await _getStoreFile(); // Inisialisasi nilai file
    if (file == null) return; // Pengecekan kondisi percabangan
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      await file.writeAsString(jsonEncode(data)); // Tunggu proses asynchronous hingga selesai
    } catch (_) {} // Tangani error jika proses di dalam try gagal
  }

  @override // Menimpa (override) method bawaan class induk
  Future<String?> read(String key) async { // Fungsi asynchronous yang mengembalikan Future
    final all = await _readAll(); // Inisialisasi nilai all
    final val = all[key]; // Inisialisasi nilai val
    return val is String ? val : _fallbackMemory[key]; // Kembalikan hasil widget/nilai dari fungsi ini
  }

  @override // Menimpa (override) method bawaan class induk
  Future<void> write(String key, String value) async { // Fungsi asynchronous yang mengembalikan Future
    _fallbackMemory[key] = value; // Eksekusi pernyataan/properti program
    final all = await _readAll(); // Inisialisasi nilai all
    all[key] = value; // Eksekusi pernyataan/properti program
    await _writeAll(all); // Tunggu proses asynchronous hingga selesai
  }

  @override // Menimpa (override) method bawaan class induk
  Future<void> delete(String key) async { // Fungsi asynchronous yang mengembalikan Future
    _fallbackMemory.remove(key); // Eksekusi pernyataan/properti program
    final all = await _readAll(); // Inisialisasi nilai all
    all.remove(key); // Eksekusi pernyataan/properti program
    await _writeAll(all); // Tunggu proses asynchronous hingga selesai
  }
}

LocalStorageAdapter createPlatformStorage() => IoFileStorageAdapter(); // Eksekusi pernyataan/properti program
