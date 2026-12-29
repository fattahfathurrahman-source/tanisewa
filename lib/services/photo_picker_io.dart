import 'dart:convert'; // Import pustaka/modul dart:convert
import 'dart:io'; // Import pustaka/modul dart:io

import 'package:flutter/material.dart'; // Import pustaka/modul package:flutter/material.dart

Future<String?> pickPlatformImageDataUri({bool preferCamera = false}) async { // Fungsi asynchronous yang mengembalikan Future
  if (!Platform.isWindows) return null; // Pengecekan kondisi percabangan
  try { // Blok eksekusi yang dijaga agar error bisa ditangani
    final result = await Process.run('powershell', [ // Inisialisasi nilai result
      '-NoProfile', // Eksekusi pernyataan/properti program
      '-STA', // Eksekusi pernyataan/properti program
      '-Command', // Eksekusi pernyataan/properti program
      r"Add-Type -AssemblyName System.Windows.Forms; $f = New-Object System.Windows.Forms.OpenFileDialog; $f.Filter = 'Gambar (*.jpg;*.jpeg;*.png;*.webp)|*.jpg;*.jpeg;*.png;*.webp'; if ($f.ShowDialog() -eq 'OK') { Write-Output $f.FileName }", // Eksekusi pernyataan/properti program
    ]);
    final path = result.stdout.toString().trim(); // Inisialisasi nilai path
    if (path.isEmpty) return null; // Pengecekan kondisi percabangan
    final file = File(path); // Inisialisasi nilai file
    if (!await file.exists()) return null; // Pengecekan kondisi percabangan
    final bytes = await file.readAsBytes(); // Inisialisasi nilai bytes
    final lower = path.toLowerCase(); // Inisialisasi nilai lower
    final mime = lower.endsWith('.png') // Inisialisasi nilai mime
        ? 'image/png' // Eksekusi pernyataan/properti program
        : lower.endsWith('.webp') // Eksekusi pernyataan/properti program
            ? 'image/webp' // Eksekusi pernyataan/properti program
            : 'image/jpeg'; // Eksekusi pernyataan/properti program
    return 'data:$mime;base64,${base64Encode(bytes)}'; // Kembalikan hasil widget/nilai dari fungsi ini
  } catch (_) { // Tangani error jika proses di dalam try gagal
    return null; // Kembalikan hasil widget/nilai dari fungsi ini
  }
}

/// On Windows Desktop, launches the native Windows Camera app (`microsoft.windows.camera:`)
/// and lets the user import the newly captured photo from Camera Roll automatically.
Future<String?> openPlatformLiveCamera(BuildContext context) async { // Fungsi asynchronous yang mengembalikan Future
  if (!Platform.isWindows) { // Pengecekan kondisi percabangan
    return pickPlatformImageDataUri(preferCamera: true); // Kembalikan hasil widget/nilai dari fungsi ini
  }

  final startedAt = DateTime.now(); // Inisialisasi nilai startedAt
  try { // Blok eksekusi yang dijaga agar error bisa ditangani
    await Process.run('cmd', ['/c', 'start', 'microsoft.windows.camera:']); // Tunggu proses asynchronous hingga selesai
  } catch (_) {} // Tangani error jika proses di dalam try gagal

  if (!context.mounted) return null; // Pengecekan kondisi percabangan

  return showDialog<String>( // Tampilkan jendela pop-up dialog konfirmasi/input
    context: context, // Eksekusi pernyataan/properti program
    builder: (ctx) => AlertDialog( // Eksekusi pernyataan/properti program
      title: const Text('Kamera Windows Dibuka'), // Tampilkan widget teks di layar
      content: const Text( // Tampilkan widget teks di layar
        'Silakan ambil foto menggunakan aplikasi Kamera Windows yang baru terbuka, lalu tekan "Gunakan Foto Terbaru" di bawah ini.', // Eksekusi pernyataan/properti program
      ),
      actions: [ // Eksekusi pernyataan/properti program
        TextButton( // Eksekusi pernyataan/properti program
          onPressed: () => Navigator.pop(ctx), // Tutup halaman/dialog ini dan kembali ke halaman sebelumnya
          child: const Text('Batal'), // Tampilkan widget teks di layar
        ),
        TextButton( // Eksekusi pernyataan/properti program
          onPressed: () async { // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
            final picked = await pickPlatformImageDataUri(preferCamera: false); // Inisialisasi nilai picked
            if (ctx.mounted) Navigator.pop(ctx, picked); // Pengecekan kondisi percabangan
          },
          child: const Text('Pilih File'), // Tampilkan widget teks di layar
        ),
        FilledButton( // Eksekusi pernyataan/properti program
          onPressed: () async { // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
            final latest = await _findLatestCameraRollImage(startedAt); // Inisialisasi nilai latest
            if (!ctx.mounted) return; // Pengecekan kondisi percabangan
            if (latest != null) { // Pengecekan kondisi percabangan
              Navigator.pop(ctx, latest); // Tutup halaman/dialog ini dan kembali ke halaman sebelumnya
            } else { // Cabang alternatif jika kondisi di atas tidak terpenuhi
              ScaffoldMessenger.of(ctx).showSnackBar( // Tampilkan notifikasi pesan singkat (SnackBar) di bawah layar
                const SnackBar( // Inisialisasi nilai variabel
                  content: Text( // Tampilkan widget teks di layar
                    'Belum ada foto baru di Camera Roll. Ambil foto dulu di Kamera Windows.', // Eksekusi pernyataan/properti program
                  ),
                ),
              );
            }
          },
          child: const Text('Gunakan Foto Terbaru'), // Tampilkan widget teks di layar
        ),
      ],
    ),
  );
}

Future<String?> _findLatestCameraRollImage(DateTime since) async { // Fungsi asynchronous yang mengembalikan Future
  final userProfile = Platform.environment['USERPROFILE']; // Inisialisasi nilai userProfile
  if (userProfile == null || userProfile.isEmpty) return null; // Pengecekan kondisi percabangan
  final dir = Directory( // Inisialisasi nilai dir
    '$userProfile${Platform.pathSeparator}Pictures${Platform.pathSeparator}Camera Roll', // Eksekusi pernyataan/properti program
  );
  if (!await dir.exists()) return null; // Pengecekan kondisi percabangan

  File? newest; // Eksekusi pernyataan/properti program
  DateTime? newestTime; // Eksekusi pernyataan/properti program
  await for (final entity in dir.list()) { // Tunggu proses asynchronous hingga selesai
    if (entity is! File) continue; // Pengecekan kondisi percabangan
    final lower = entity.path.toLowerCase(); // Inisialisasi nilai lower
    if (!lower.endsWith('.jpg') && // Pengecekan kondisi percabangan
        !lower.endsWith('.jpeg') && // Eksekusi pernyataan/properti program
        !lower.endsWith('.png')) { // Eksekusi pernyataan/properti program
      continue; // Eksekusi pernyataan/properti program
    }
    final stat = await entity.stat(); // Inisialisasi nilai stat
    if (stat.modified.isAfter(since.subtract(const Duration(seconds: 5))) && // Pengecekan kondisi percabangan
        (newestTime == null || stat.modified.isAfter(newestTime))) { // Eksekusi pernyataan/properti program
      newest = entity; // Eksekusi pernyataan/properti program
      newestTime = stat.modified; // Eksekusi pernyataan/properti program
    }
  }

  if (newest == null) return null; // Pengecekan kondisi percabangan
  final bytes = await newest.readAsBytes(); // Inisialisasi nilai bytes
  final mime = newest.path.toLowerCase().endsWith('.png') // Inisialisasi nilai mime
      ? 'image/png' // Eksekusi pernyataan/properti program
      : 'image/jpeg'; // Eksekusi pernyataan/properti program
  return 'data:$mime;base64,${base64Encode(bytes)}'; // Kembalikan hasil widget/nilai dari fungsi ini
}
