import 'package:flutter/material.dart';

import 'photo_picker_stub.dart'
    if (dart.library.io) 'photo_picker_io.dart'
    if (dart.library.js_interop) 'photo_picker_web.dart';

/// Opens native gallery/file chooser and returns a `data:image/...;base64,...` URI.
Future<String?> pickSystemImageDataUri({bool preferCamera = false}) =>
    pickPlatformImageDataUri(preferCamera: preferCamera);

/// Opens the device's real live camera viewfinder (WebRTC on Web, Windows Camera on Desktop)
/// and returns the captured photo as a `data:image/jpeg;base64,...` URI.
Future<String?> openLiveCameraCapture(BuildContext context) =>
    openPlatformLiveCamera(context);
