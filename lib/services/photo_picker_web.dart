import 'dart:async';
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

import '../theme/tanisewa_theme.dart';

Future<String?> pickPlatformImageDataUri({bool preferCamera = false}) async {
  final completer = Completer<String?>();
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = 'image/*';
  if (preferCamera) {
    input.setAttribute('capture', 'environment');
  }

  input.onchange = ((web.Event _) {
    final files = input.files;
    if (files == null || files.length == 0) {
      if (!completer.isCompleted) completer.complete(null);
      return;
    }
    final file = files.item(0);
    if (file == null) {
      if (!completer.isCompleted) completer.complete(null);
      return;
    }
    final reader = web.FileReader();
    reader.onload = ((web.Event _) {
      final res = reader.result;
      if (!completer.isCompleted) {
        completer.complete(res?.dartify()?.toString());
      }
    }).toJS;
    reader.onerror = ((web.Event _) {
      if (!completer.isCompleted) completer.complete(null);
    }).toJS;
    reader.readAsDataURL(file);
  }).toJS;

  input.click();
  return completer.future.timeout(
    const Duration(minutes: 2),
    onTimeout: () => null,
  );
}

Future<String?> openPlatformLiveCamera(BuildContext context) {
  return showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const _WebLiveCameraDialog(),
  );
}

class _WebLiveCameraDialog extends StatefulWidget {
  const _WebLiveCameraDialog();

  @override
  State<_WebLiveCameraDialog> createState() => _WebLiveCameraDialogState();
}

class _WebLiveCameraDialogState extends State<_WebLiveCameraDialog> {
  static int _viewCounter = 0;

  late final String _viewType;
  late final web.HTMLVideoElement _videoElement;
  web.MediaStream? _stream;

  bool _initializing = true;
  bool _useFrontCamera = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _viewCounter++;
    _viewType = 'tanisewa-live-camera-$_viewCounter';
    _videoElement = web.HTMLVideoElement()
      ..autoplay = true
      ..muted = true
      ..setAttribute('playsinline', 'true')
      ..style.width = '100%'
      ..style.height = '100%'
      ..style.objectFit = 'cover'
      ..style.backgroundColor = '#150C09';

    ui_web.platformViewRegistry.registerViewFactory(
      _viewType,
      (int viewId) => _videoElement,
    );

    _startCamera();
  }

  Future<void> _startCamera() async {
    _stopTracks();
    setState(() {
      _initializing = true;
      _errorMessage = null;
    });

    try {
      final facing = _useFrontCamera ? 'user' : 'environment';
      final videoConstraints = <String, Object?>{
        'facingMode': {'ideal': facing},
        'width': {'ideal': 1280},
        'height': {'ideal': 720},
      }.jsify();

      web.MediaStream? stream;
      try {
        stream = await web.window.navigator.mediaDevices
            .getUserMedia(
              web.MediaStreamConstraints(
                video: videoConstraints ?? true.toJS,
                audio: false.toJS,
              ),
            )
            .toDart;
      } catch (_) {
        // Fallback to any available camera if facingMode constraint isn't supported
        stream = await web.window.navigator.mediaDevices
            .getUserMedia(
              web.MediaStreamConstraints(
                video: true.toJS,
                audio: false.toJS,
              ),
            )
            .toDart;
      }

      if (!mounted) {
        _stopStream(stream);
        return;
      }

      _stream = stream;
      _videoElement.srcObject = stream;
      try {
        await _videoElement.play().toDart;
      } catch (_) {}

      if (mounted) {
        setState(() {
          _initializing = false;
          _errorMessage = null;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _initializing = false;
        _errorMessage =
            'Kamera tidak dapat diakses. Pastikan izin kamera di browser Chrome/Edge sudah diizinkan dan perangkat memiliki kamera.';
      });
    }
  }

  void _stopTracks() {
    _stopStream(_stream);
    _stream = null;
    _videoElement.srcObject = null;
  }

  void _stopStream(web.MediaStream? stream) {
    if (stream == null) return;
    final tracks = stream.getTracks().toDart;
    for (final track in tracks) {
      track.stop();
    }
  }

  void _captureFrame() {
    final width = _videoElement.videoWidth;
    final height = _videoElement.videoHeight;
    if (width <= 0 || height <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kamera belum siap, coba sesaat lagi.')),
      );
      return;
    }

    final canvas = web.HTMLCanvasElement()
      ..width = width
      ..height = height;
    final ctx = canvas.getContext('2d') as web.CanvasRenderingContext2D?;
    if (ctx == null) return;

    ctx.drawImage(_videoElement, 0, 0, width.toDouble(), height.toDouble());
    final dataUrl = canvas.toDataURL('image/jpeg', 0.9.toJS);

    _stopTracks();
    if (mounted) {
      Navigator.pop(context, dataUrl);
    }
  }

  Future<void> _fallbackPickGallery() async {
    _stopTracks();
    final picked = await pickPlatformImageDataUri(preferCamera: false);
    if (mounted) {
      Navigator.pop(context, picked);
    }
  }

  @override
  void dispose() {
    _stopTracks();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF1B110E),
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TaniSewaRadius.lg),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: TaniSewaSpacing.gutterMd,
                vertical: TaniSewaSpacing.gutterSm,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.photo_camera_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Kamera Langsung',
                      style: TextStyle(
                        fontFamily: TaniSewaTextStyles.fontInstrument,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Putar Kamera (Depan / Belakang)',
                    icon: const Icon(
                      Icons.cameraswitch_outlined,
                      color: Colors.white,
                    ),
                    onPressed: _initializing
                        ? null
                        : () {
                            _useFrontCamera = !_useFrontCamera;
                            _startCamera();
                          },
                  ),
                  IconButton(
                    tooltip: 'Tutup',
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                    onPressed: () {
                      _stopTracks();
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ),

            // Live Viewfinder Area
            AspectRatio(
              aspectRatio: 4 / 3,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  HtmlElementView(viewType: _viewType),
                  if (_initializing)
                    Container(
                      color: const Color(0xFF150C09),
                      alignment: Alignment.center,
                      child: const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(color: Colors.white),
                          SizedBox(height: 12),
                          Text(
                            'Membuka kamera perangkat...',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  if (_errorMessage != null)
                    Container(
                      color: const Color(0xFF150C09),
                      padding: const EdgeInsets.all(20),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.videocam_off_outlined,
                            color: Color(0xFFFFB4AB),
                            size: 40,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              OutlinedButton.icon(
                                onPressed: _startCamera,
                                icon: const Icon(
                                  Icons.refresh_rounded,
                                  size: 16,
                                  color: Colors.white,
                                ),
                                label: const Text(
                                  'Coba Lagi',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                              FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: TaniSewaColors.primary,
                                ),
                                onPressed: _fallbackPickGallery,
                                icon: const Icon(
                                  Icons.photo_library_outlined,
                                  size: 16,
                                ),
                                label: const Text('Pilih File'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),

            // Shutter Controls
            Padding(
              padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white38),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () {
                        _stopTracks();
                        Navigator.pop(context);
                      },
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: TaniSewaSpacing.gutterMd),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: TaniSewaColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: (_initializing || _errorMessage != null)
                          ? null
                          : _captureFrame,
                      icon: const Icon(Icons.camera_alt_rounded),
                      label: const Text('Ambil Foto'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
