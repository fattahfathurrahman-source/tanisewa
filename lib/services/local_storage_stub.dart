import 'local_storage.dart'; // ambil modul local_storage.dart

class InMemoryStorageAdapter implements LocalStorageAdapter { // cetakan data InMemoryStorageAdapter
  final Map<String, String> _map = {}; // siapkan variabel _map

  @override // ubah fungsi bawaan
  Future<String?> read(String key) async => _map[key]; // proses yang menunggu hasil dari server atau perangkat

  @override // ubah fungsi bawaan
  Future<void> write(String key, String value) async { // proses yang menunggu hasil dari server atau perangkat
    _map[key] = value; // jalankan perintah ini
  }

  @override // ubah fungsi bawaan
  Future<void> delete(String key) async { // proses yang menunggu hasil dari server atau perangkat
    _map.remove(key); // jalankan perintah ini
  }
}

LocalStorageAdapter createPlatformStorage() => InMemoryStorageAdapter(); // jalankan perintah ini
