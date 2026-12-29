import 'package:flutter/material.dart'; // Import pustaka/modul package:flutter/material.dart

import 'photo_picker_stub.dart' // Import pustaka/modul photo_picker_stub.dart
    if (dart.library.io) 'photo_picker_io.dart' // Pengecekan kondisi percabangan
    if (dart.library.js_interop) 'photo_picker_web.dart'; // Pengecekan kondisi percabangan

/// Opens native gallery/file chooser and returns a `data:image/...;base64,...` URI.
Future<String?> pickSystemImageDataUri({bool preferCamera = false}) => // Fungsi asynchronous yang mengembalikan Future
    pickPlatformImageDataUri(preferCamera: preferCamera); // Eksekusi pernyataan/properti program

/// Opens the device's real live camera viewfinder (WebRTC on Web, Windows Camera on Desktop)
/// and returns the captured photo as a `data:image/jpeg;base64,...` URI.
Future<String?> openLiveCameraCapture(BuildContext context) => // Fungsi asynchronous yang mengembalikan Future
    openPlatformLiveCamera(context); // Eksekusi pernyataan/properti program
