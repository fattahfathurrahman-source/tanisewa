import 'dart:convert'; // ambil modul dart:convert
import 'dart:io'; // ambil modul dart:io

import 'local_storage.dart'; // ambil modul local_storage.dart

class IoFileStorageAdapter implements LocalStorageAdapter { // cetakan data IoFileStorageAdapter
  File? _resolvedFile; // jalankan perintah ini
  final Map<String, String> _fallbackMemory = {}; // siapkan variabel _fallbackMemory

  Future<File?> _getStoreFile() async { // proses yang menunggu hasil dari server atau perangkat
    if (_resolvedFile != null) return _resolvedFile; // cek kalau datanya sudah ada
    try { // coba jalankan proses berikut
      final home = Platform.environment['APPDATA'] ?? // siapkan variabel home
          Platform.environment['HOME'] ?? // jalankan perintah ini
          Directory.systemTemp.path; // jalankan perintah ini
      final dir = Directory('$home${Platform.pathSeparator}tanisewa_local_db'); // siapkan variabel dir
      if (!await dir.exists()) { // cek kondisi sebelum lanjut
        await dir.create(recursive: true); // tunggu sampai prosesnya selesai
      }
      _resolvedFile = File('${dir.path}${Platform.pathSeparator}tanisewa_state_v2.json'); // jalankan perintah ini
      return _resolvedFile; // kirim hasil baliknya
    } catch (_) { // tangkap pesan gagalnya kalau error
      return null; // kirim hasil baliknya
    }
  }

  Future<Map<String, dynamic>> _readAll() async { // proses yang menunggu hasil dari server atau perangkat
    final file = await _getStoreFile(); // siapkan variabel file
    if (file == null) return Map<String, dynamic>.from(_fallbackMemory); // cek kalau datanya belum ada
    try { // coba jalankan proses berikut
      if (!await file.exists()) return {}; // cek kondisi sebelum lanjut
      final raw = await file.readAsString(); // siapkan variabel raw
      if (raw.trim().isEmpty) return {}; // cek kalau isiannya masih kosong
      final decoded = jsonDecode(raw); // siapkan variabel decoded
      if (decoded is Map<String, dynamic>) return decoded; // cek kondisi sebelum lanjut
    } catch (_) {} // tangkap pesan gagalnya kalau error
    return {}; // kirim hasil baliknya
  }

  Future<void> _writeAll(Map<String, dynamic> data) async { // proses yang menunggu hasil dari server atau perangkat
    final file = await _getStoreFile(); // siapkan variabel file
    if (file == null) return; // cek kalau datanya belum ada
    try { // coba jalankan proses berikut
      await file.writeAsString(jsonEncode(data)); // tunggu sampai prosesnya selesai
    } catch (_) {} // tangkap pesan gagalnya kalau error
  }

  @override // ubah fungsi bawaan
  Future<String?> read(String key) async { // proses yang menunggu hasil dari server atau perangkat
    final all = await _readAll(); // siapkan variabel all
    final val = all[key]; // siapkan variabel val
    return val is String ? val : _fallbackMemory[key]; // kirim hasil baliknya
  }

  @override // ubah fungsi bawaan
  Future<void> write(String key, String value) async { // proses yang menunggu hasil dari server atau perangkat
    _fallbackMemory[key] = value; // jalankan perintah ini
    final all = await _readAll(); // siapkan variabel all
    all[key] = value; // jalankan perintah ini
    await _writeAll(all); // tunggu sampai prosesnya selesai
  }

  @override // ubah fungsi bawaan
  Future<void> delete(String key) async { // proses yang menunggu hasil dari server atau perangkat
    _fallbackMemory.remove(key); // jalankan perintah ini
    final all = await _readAll(); // siapkan variabel all
    all.remove(key); // jalankan perintah ini
    await _writeAll(all); // tunggu sampai prosesnya selesai
  }
}

LocalStorageAdapter createPlatformStorage() => IoFileStorageAdapter(); // jalankan perintah ini
