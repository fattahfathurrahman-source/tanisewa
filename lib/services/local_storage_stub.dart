import 'local_storage.dart'; // Import pustaka/modul local_storage.dart

class InMemoryStorageAdapter implements LocalStorageAdapter { // Definisi class InMemoryStorageAdapter
  final Map<String, String> _map = {}; // Inisialisasi nilai _map

  @override // Menimpa (override) method bawaan class induk
  Future<String?> read(String key) async => _map[key]; // Fungsi asynchronous yang mengembalikan Future

  @override // Menimpa (override) method bawaan class induk
  Future<void> write(String key, String value) async { // Fungsi asynchronous yang mengembalikan Future
    _map[key] = value; // Eksekusi pernyataan/properti program
  }

  @override // Menimpa (override) method bawaan class induk
  Future<void> delete(String key) async { // Fungsi asynchronous yang mengembalikan Future
    _map.remove(key); // Eksekusi pernyataan/properti program
  }
}

LocalStorageAdapter createPlatformStorage() => InMemoryStorageAdapter(); // Eksekusi pernyataan/properti program
