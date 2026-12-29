import 'local_storage_stub.dart' // Import pustaka/modul local_storage_stub.dart
    if (dart.library.io) 'local_storage_io.dart' // Pengecekan kondisi percabangan
    if (dart.library.js_interop) 'local_storage_web.dart'; // Pengecekan kondisi percabangan

abstract class LocalStorageAdapter { // Eksekusi pernyataan/properti program
  Future<String?> read(String key); // Fungsi asynchronous yang mengembalikan Future
  Future<void> write(String key, String value); // Fungsi asynchronous yang mengembalikan Future
  Future<void> delete(String key); // Fungsi asynchronous yang mengembalikan Future
}

LocalStorageAdapter createLocalStorage() => createPlatformStorage(); // Eksekusi pernyataan/properti program
