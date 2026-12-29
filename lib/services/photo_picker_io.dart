import 'dart:convert'; // ambil modul dart:convert
import 'dart:io'; // ambil modul dart:io

import 'package:flutter/material.dart'; // ambil modul material.dart

Future<String?> pickPlatformImageDataUri({bool preferCamera = false}) async { // proses yang menunggu hasil dari server atau perangkat
  if (!Platform.isWindows) return null; // cek kondisi sebelum lanjut
  try { // coba jalankan proses berikut
    final result = await Process.run('powershell', [ // siapkan variabel result
      '-NoProfile', // teks yang dikirim atau ditampilkan
      '-STA', // teks yang dikirim atau ditampilkan
      '-Command', // teks yang dikirim atau ditampilkan
      r"Add-Type -AssemblyName System.Windows.Forms; $f = New-Object System.Windows.Forms.OpenFileDialog; $f.Filter = 'Gambar (*.jpg;*.jpeg;*.png;*.webp)|*.jpg;*.jpeg;*.png;*.webp'; if ($f.ShowDialog() -eq 'OK') { Write-Output $f.FileName }", // jalankan perintah ini
    ]);
    final path = result.stdout.toString().trim(); // siapkan variabel path
    if (path.isEmpty) return null; // cek kalau isiannya masih kosong
    final file = File(path); // siapkan variabel file
    if (!await file.exists()) return null; // cek kondisi sebelum lanjut
    final bytes = await file.readAsBytes(); // siapkan variabel bytes
    final lower = path.toLowerCase(); // siapkan variabel lower
    final mime = lower.endsWith('.png') // siapkan variabel mime
        ? 'image/png' // jalankan perintah ini
        : lower.endsWith('.webp') // isi nilai untuk 
            ? 'image/webp' // jalankan perintah ini
            : 'image/jpeg'; // jalankan perintah ini
    return 'data:$mime;base64,${base64Encode(bytes)}'; // kirim hasil baliknya
  } catch (_) { // tangkap pesan gagalnya kalau error
    return null; // kirim hasil baliknya
  }
}

/// On Windows Desktop, launches the native Windows Camera app (`microsoft.windows.camera:`)
/// and lets the user import the newly captured photo from Camera Roll automatically.
Future<String?> openPlatformLiveCamera(BuildContext context) async { // proses yang menunggu hasil dari server atau perangkat
  if (!Platform.isWindows) { // cek kondisi sebelum lanjut
    return pickPlatformImageDataUri(preferCamera: true); // kirim hasil baliknya
  }

  final startedAt = DateTime.now(); // siapkan variabel startedAt
  try { // coba jalankan proses berikut
    await Process.run('cmd', ['/c', 'start', 'microsoft.windows.camera:']); // tunggu sampai prosesnya selesai
  } catch (_) {} // tangkap pesan gagalnya kalau error

  if (!context.mounted) return null; // cek kondisi sebelum lanjut

  return showDialog<String>( // munculkan jendela pop-up
    context: context, // isi nilai untuk context
    builder: (ctx) => AlertDialog( // isi nilai untuk builder
      title: const Text('Kamera Windows Dibuka'), // tulisan yang tampil di layar
      content: const Text( // tulisan yang tampil di layar
        'Silakan ambil foto menggunakan aplikasi Kamera Windows yang baru terbuka, lalu tekan "Gunakan Foto Terbaru" di bawah ini.', // teks yang dikirim atau ditampilkan
      ),
      actions: [ // isi nilai untuk actions
        TextButton( // jalankan perintah ini
          onPressed: () => Navigator.pop(ctx), // tutup halaman ini dan kembali
          child: const Text('Batal'), // tulisan yang tampil di layar
        ),
        TextButton( // jalankan perintah ini
          onPressed: () async { // aksi saat tombol ditekan atau diubah
            final picked = await pickPlatformImageDataUri(preferCamera: false); // siapkan variabel picked
            if (ctx.mounted) Navigator.pop(ctx, picked); // cek kondisi sebelum lanjut
          },
          child: const Text('Pilih File'), // tulisan yang tampil di layar
        ),
        FilledButton( // jalankan perintah ini
          onPressed: () async { // aksi saat tombol ditekan atau diubah
            final latest = await _findLatestCameraRollImage(startedAt); // siapkan variabel latest
            if (!ctx.mounted) return; // cek kondisi sebelum lanjut
            if (latest != null) { // cek kalau datanya sudah ada
              Navigator.pop(ctx, latest); // tutup halaman ini dan kembali
            } else { // kalau kondisi di atas gak terpenuhi, jalankan ini
              ScaffoldMessenger.of(ctx).showSnackBar( // munculkan pesan info singkat di bawah layar
                const SnackBar( // siapkan variabel data
                  content: Text( // tulisan yang tampil di layar
                    'Belum ada foto baru di Camera Roll. Ambil foto dulu di Kamera Windows.', // teks yang dikirim atau ditampilkan
                  ),
                ),
              );
            }
          },
          child: const Text('Gunakan Foto Terbaru'), // tulisan yang tampil di layar
        ),
      ],
    ),
  );
}

Future<String?> _findLatestCameraRollImage(DateTime since) async { // proses yang menunggu hasil dari server atau perangkat
  final userProfile = Platform.environment['USERPROFILE']; // siapkan variabel userProfile
  if (userProfile == null || userProfile.isEmpty) return null; // cek kalau isiannya masih kosong
  final dir = Directory( // siapkan variabel dir
    '$userProfile${Platform.pathSeparator}Pictures${Platform.pathSeparator}Camera Roll', // teks yang dikirim atau ditampilkan
  );
  if (!await dir.exists()) return null; // cek kondisi sebelum lanjut

  File? newest; // jalankan perintah ini
  DateTime? newestTime; // jalankan perintah ini
  await for (final entity in dir.list()) { // tunggu sampai prosesnya selesai
    if (entity is! File) continue; // cek kondisi sebelum lanjut
    final lower = entity.path.toLowerCase(); // siapkan variabel lower
    if (!lower.endsWith('.jpg') && // cek kondisi sebelum lanjut
        !lower.endsWith('.jpeg') && // jalankan perintah ini
        !lower.endsWith('.png')) { // jalankan perintah ini
      continue; // jalankan perintah ini
    }
    final stat = await entity.stat(); // siapkan variabel stat
    if (stat.modified.isAfter(since.subtract(const Duration(seconds: 5))) && // cek kondisi sebelum lanjut
        (newestTime == null || stat.modified.isAfter(newestTime))) { // jalankan perintah ini
      newest = entity; // jalankan perintah ini
      newestTime = stat.modified; // jalankan perintah ini
    }
  }

  if (newest == null) return null; // cek kalau datanya belum ada
  final bytes = await newest.readAsBytes(); // siapkan variabel bytes
  final mime = newest.path.toLowerCase().endsWith('.png') // siapkan variabel mime
      ? 'image/png' // jalankan perintah ini
      : 'image/jpeg'; // jalankan perintah ini
  return 'data:$mime;base64,${base64Encode(bytes)}'; // kirim hasil baliknya
}
