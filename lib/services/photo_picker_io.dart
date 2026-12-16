import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

Future<String?> pickPlatformImageDataUri({bool preferCamera = false}) async {
  if (!Platform.isWindows) return null;
  try {
    final result = await Process.run('powershell', [
      '-NoProfile',
      '-STA',
      '-Command',
      r"Add-Type -AssemblyName System.Windows.Forms; $f = New-Object System.Windows.Forms.OpenFileDialog; $f.Filter = 'Gambar (*.jpg;*.jpeg;*.png;*.webp)|*.jpg;*.jpeg;*.png;*.webp'; if ($f.ShowDialog() -eq 'OK') { Write-Output $f.FileName }",
    ]);
    final path = result.stdout.toString().trim();
    if (path.isEmpty) return null;
    final file = File(path);
    if (!await file.exists()) return null;
    final bytes = await file.readAsBytes();
    final lower = path.toLowerCase();
    final mime = lower.endsWith('.png')
        ? 'image/png'
        : lower.endsWith('.webp')
            ? 'image/webp'
            : 'image/jpeg';
    return 'data:$mime;base64,${base64Encode(bytes)}';
  } catch (_) {
    return null;
  }
}

/// On Windows Desktop, launches the native Windows Camera app (`microsoft.windows.camera:`)
/// and lets the user import the newly captured photo from Camera Roll automatically.
Future<String?> openPlatformLiveCamera(BuildContext context) async {
  if (!Platform.isWindows) {
    return pickPlatformImageDataUri(preferCamera: true);
  }

  final startedAt = DateTime.now();
  try {
    await Process.run('cmd', ['/c', 'start', 'microsoft.windows.camera:']);
  } catch (_) {}

  if (!context.mounted) return null;

  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Kamera Windows Dibuka'),
      content: const Text(
        'Silakan ambil foto menggunakan aplikasi Kamera Windows yang baru terbuka, lalu tekan "Gunakan Foto Terbaru" di bawah ini.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () async {
            final picked = await pickPlatformImageDataUri(preferCamera: false);
            if (ctx.mounted) Navigator.pop(ctx, picked);
          },
          child: const Text('Pilih File'),
        ),
        FilledButton(
          onPressed: () async {
            final latest = await _findLatestCameraRollImage(startedAt);
            if (!ctx.mounted) return;
            if (latest != null) {
              Navigator.pop(ctx, latest);
            } else {
              ScaffoldMessenger.of(ctx).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Belum ada foto baru di Camera Roll. Ambil foto dulu di Kamera Windows.',
                  ),
                ),
              );
            }
          },
          child: const Text('Gunakan Foto Terbaru'),
        ),
      ],
    ),
  );
}

Future<String?> _findLatestCameraRollImage(DateTime since) async {
  final userProfile = Platform.environment['USERPROFILE'];
  if (userProfile == null || userProfile.isEmpty) return null;
  final dir = Directory(
    '$userProfile${Platform.pathSeparator}Pictures${Platform.pathSeparator}Camera Roll',
  );
  if (!await dir.exists()) return null;

  File? newest;
  DateTime? newestTime;
  await for (final entity in dir.list()) {
    if (entity is! File) continue;
    final lower = entity.path.toLowerCase();
    if (!lower.endsWith('.jpg') &&
        !lower.endsWith('.jpeg') &&
        !lower.endsWith('.png')) {
      continue;
    }
    final stat = await entity.stat();
    if (stat.modified.isAfter(since.subtract(const Duration(seconds: 5))) &&
        (newestTime == null || stat.modified.isAfter(newestTime))) {
      newest = entity;
      newestTime = stat.modified;
    }
  }

  if (newest == null) return null;
  final bytes = await newest.readAsBytes();
  final mime = newest.path.toLowerCase().endsWith('.png')
      ? 'image/png'
      : 'image/jpeg';
  return 'data:$mime;base64,${base64Encode(bytes)}';
}
