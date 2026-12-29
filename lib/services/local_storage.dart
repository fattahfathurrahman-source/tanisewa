import 'local_storage_stub.dart' // ambil modul local_storage_stub.dart
    if (dart.library.io) 'local_storage_io.dart' // cek kondisi sebelum lanjut
    if (dart.library.js_interop) 'local_storage_web.dart'; // cek kondisi sebelum lanjut

abstract class LocalStorageAdapter { // jalankan perintah ini
  Future<String?> read(String key); // proses yang menunggu hasil dari server atau perangkat
  Future<void> write(String key, String value); // proses yang menunggu hasil dari server atau perangkat
  Future<void> delete(String key); // proses yang menunggu hasil dari server atau perangkat
}

LocalStorageAdapter createLocalStorage() => createPlatformStorage(); // jalankan perintah ini
