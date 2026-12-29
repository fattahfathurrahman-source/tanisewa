import 'package:flutter/material.dart'; // ambil modul material.dart

import 'photo_picker_stub.dart' // ambil modul photo_picker_stub.dart
    if (dart.library.io) 'photo_picker_io.dart' // cek kondisi sebelum lanjut
    if (dart.library.js_interop) 'photo_picker_web.dart'; // cek kondisi sebelum lanjut

/// Opens native gallery/file chooser and returns a `data:image/...;base64,...` URI.
Future<String?> pickSystemImageDataUri({bool preferCamera = false}) => // proses yang menunggu hasil dari server atau perangkat
    pickPlatformImageDataUri(preferCamera: preferCamera); // jalankan perintah ini

/// Opens the device's real live camera viewfinder (WebRTC on Web, Windows Camera on Desktop)
/// and returns the captured photo as a `data:image/jpeg;base64,...` URI.
Future<String?> openLiveCameraCapture(BuildContext context) => // proses yang menunggu hasil dari server atau perangkat
    openPlatformLiveCamera(context); // jalankan perintah ini
