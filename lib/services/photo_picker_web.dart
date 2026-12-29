import 'dart:async'; // ambil modul dart:async
import 'dart:js_interop'; // ambil modul dart:js_interop
import 'dart:ui_web' as ui_web; // ambil modul dart:ui_web

import 'package:flutter/material.dart'; // ambil modul material.dart
import 'package:web/web.dart' as web; // ambil modul web.dart

import '../theme/tanisewa_theme.dart'; // ambil modul tanisewa_theme.dart

Future<String?> pickPlatformImageDataUri({bool preferCamera = false}) async { // proses yang menunggu hasil dari server atau perangkat
  final completer = Completer<String?>(); // siapkan variabel completer
  final input = web.HTMLInputElement() // siapkan variabel input
    ..type = 'file' // jalankan perintah ini
    ..accept = 'image/*'; // jalankan perintah ini
  if (preferCamera) { // cek kondisi sebelum lanjut
    input.setAttribute('capture', 'environment'); // jalankan perintah ini
  }

  input.onchange = ((web.Event _) { // jalankan perintah ini
    final files = input.files; // siapkan variabel files
    if (files == null || files.length == 0) { // cek kalau datanya belum ada
      if (!completer.isCompleted) completer.complete(null); // cek kondisi sebelum lanjut
      return; // jalankan perintah ini
    }
    final file = files.item(0); // siapkan variabel file
    if (file == null) { // cek kalau datanya belum ada
      if (!completer.isCompleted) completer.complete(null); // cek kondisi sebelum lanjut
      return; // jalankan perintah ini
    }
    final reader = web.FileReader(); // siapkan variabel reader
    reader.onload = ((web.Event _) { // jalankan perintah ini
      final res = reader.result; // siapkan variabel res
      if (!completer.isCompleted) { // cek kondisi sebelum lanjut
        completer.complete(res?.dartify()?.toString()); // jalankan perintah ini
      }
    }).toJS; // jalankan perintah ini
    reader.onerror = ((web.Event _) { // jalankan perintah ini
      if (!completer.isCompleted) completer.complete(null); // cek kondisi sebelum lanjut
    }).toJS; // jalankan perintah ini
    reader.readAsDataURL(file); // jalankan perintah ini
  }).toJS; // jalankan perintah ini

  input.click(); // jalankan perintah ini
  return completer.future.timeout( // kirim hasil baliknya
    const Duration(minutes: 2), // siapkan variabel data
    onTimeout: () => null, // isi nilai untuk onTimeout
  );
}

Future<String?> openPlatformLiveCamera(BuildContext context) { // proses yang menunggu hasil dari server atau perangkat
  return showDialog<String>( // munculkan jendela pop-up
    context: context, // isi nilai untuk context
    barrierDismissible: false, // isi nilai untuk barrierDismissible
    builder: (_) => const _WebLiveCameraDialog(), // isi nilai untuk builder
  );
}

class _WebLiveCameraDialog extends StatefulWidget { // cetakan data _WebLiveCameraDialog
  const _WebLiveCameraDialog(); // siapkan variabel data

  @override // ubah fungsi bawaan
  State<_WebLiveCameraDialog> createState() => _WebLiveCameraDialogState(); // jalankan perintah ini
}

class _WebLiveCameraDialogState extends State<_WebLiveCameraDialog> { // pengatur tampilan untuk WebLiveCameraDialog
  static int _viewCounter = 0; // jalankan perintah ini

  late final String _viewType; // jalankan perintah ini
  late final web.HTMLVideoElement _videoElement; // jalankan perintah ini
  web.MediaStream? _stream; // jalankan perintah ini

  bool _initializing = true; // jalankan perintah ini
  bool _useFrontCamera = false; // jalankan perintah ini
  String? _errorMessage; // jalankan perintah ini

  @override // ubah fungsi bawaan
  void initState() { // jalan otomatis pas halaman baru dibuka
    super.initState(); // jalankan persiapan awal halaman
    _viewCounter++; // jalankan perintah ini
    _viewType = 'tanisewa-live-camera-$_viewCounter'; // jalankan perintah ini
    _videoElement = web.HTMLVideoElement() // jalankan perintah ini
      ..autoplay = true // jalankan perintah ini
      ..muted = true // jalankan perintah ini
      ..setAttribute('playsinline', 'true') // jalankan perintah ini
      ..style.width = '100%' // jalankan perintah ini
      ..style.height = '100%' // jalankan perintah ini
      ..style.objectFit = 'cover' // jalankan perintah ini
      ..style.backgroundColor = '#150C09'; // jalankan perintah ini

    ui_web.platformViewRegistry.registerViewFactory( // jalankan perintah ini
      _viewType, // jalankan perintah ini
      (int viewId) => _videoElement, // jalankan perintah ini
    );

    _startCamera(); // jalankan perintah ini
  }

  Future<void> _startCamera() async { // proses yang menunggu hasil dari server atau perangkat
    _stopTracks(); // jalankan perintah ini
    setState(() { // perbarui tampilan layar dengan data baru
      _initializing = true; // jalankan perintah ini
      _errorMessage = null; // jalankan perintah ini
    });

    try { // coba jalankan proses berikut
      final facing = _useFrontCamera ? 'user' : 'environment'; // siapkan variabel facing
      final videoConstraints = <String, Object?>{ // siapkan variabel videoConstraints
        'facingMode': {'ideal': facing}, // teks yang dikirim atau ditampilkan
        'width': {'ideal': 1280}, // teks yang dikirim atau ditampilkan
        'height': {'ideal': 720}, // teks yang dikirim atau ditampilkan
      }.jsify(); // jalankan perintah ini

      web.MediaStream? stream; // jalankan perintah ini
      try { // coba jalankan proses berikut
        stream = await web.window.navigator.mediaDevices // jalankan perintah ini
            .getUserMedia( // jalankan perintah ini
              web.MediaStreamConstraints( // jalankan perintah ini
                video: videoConstraints ?? true.toJS, // isi nilai untuk video
                audio: false.toJS, // isi nilai untuk audio
              ),
            )
            .toDart; // jalankan perintah ini
      } catch (_) { // tangkap pesan gagalnya kalau error
        // Fallback to any available camera if facingMode constraint isn't supported
        stream = await web.window.navigator.mediaDevices // jalankan perintah ini
            .getUserMedia( // jalankan perintah ini
              web.MediaStreamConstraints( // jalankan perintah ini
                video: true.toJS, // isi nilai untuk video
                audio: false.toJS, // isi nilai untuk audio
              ),
            )
            .toDart; // jalankan perintah ini
      }

      if (!mounted) { // pastikan halaman masih terbuka sebelum lanjut
        _stopStream(stream); // jalankan perintah ini
        return; // jalankan perintah ini
      }

      _stream = stream; // jalankan perintah ini
      _videoElement.srcObject = stream; // jalankan perintah ini
      try { // coba jalankan proses berikut
        await _videoElement.play().toDart; // tunggu sampai prosesnya selesai
      } catch (_) {} // tangkap pesan gagalnya kalau error

      if (mounted) { // cek kondisi sebelum lanjut
        setState(() { // perbarui tampilan layar dengan data baru
          _initializing = false; // jalankan perintah ini
          _errorMessage = null; // jalankan perintah ini
        });
      }
    } catch (e) { // tangkap pesan gagalnya kalau error
      if (!mounted) return; // pastikan halaman masih terbuka sebelum lanjut
      setState(() { // perbarui tampilan layar dengan data baru
        _initializing = false; // jalankan perintah ini
        _errorMessage = // jalankan perintah ini
            'Kamera tidak dapat diakses. Pastikan izin kamera di browser Chrome/Edge sudah diizinkan dan perangkat memiliki kamera.'; // teks yang dikirim atau ditampilkan
      });
    }
  }

  void _stopTracks() { // jalankan perintah ini
    _stopStream(_stream); // jalankan perintah ini
    _stream = null; // jalankan perintah ini
    _videoElement.srcObject = null; // jalankan perintah ini
  }

  void _stopStream(web.MediaStream? stream) { // jalankan perintah ini
    if (stream == null) return; // cek kalau datanya belum ada
    final tracks = stream.getTracks().toDart; // siapkan variabel tracks
    for (final track in tracks) { // ulang untuk semua data di daftar
      track.stop(); // jalankan perintah ini
    }
  }

  void _captureFrame() { // jalankan perintah ini
    final width = _videoElement.videoWidth; // siapkan variabel width
    final height = _videoElement.videoHeight; // siapkan variabel height
    if (width <= 0 || height <= 0) { // cek kondisi sebelum lanjut
      ScaffoldMessenger.of(context).showSnackBar( // munculkan pesan info singkat di bawah layar
        const SnackBar(content: Text('Kamera belum siap, coba sesaat lagi.')), // siapkan variabel data
      );
      return; // jalankan perintah ini
    }

    final canvas = web.HTMLCanvasElement() // siapkan variabel canvas
      ..width = width // jalankan perintah ini
      ..height = height; // jalankan perintah ini
    final ctx = canvas.getContext('2d') as web.CanvasRenderingContext2D?; // siapkan variabel ctx
    if (ctx == null) return; // cek kalau datanya belum ada

    ctx.drawImage(_videoElement, 0, 0, width.toDouble(), height.toDouble()); // jalankan perintah ini
    final dataUrl = canvas.toDataURL('image/jpeg', 0.9.toJS); // siapkan variabel dataUrl

    _stopTracks(); // jalankan perintah ini
    if (mounted) { // cek kondisi sebelum lanjut
      Navigator.pop(context, dataUrl); // tutup halaman ini dan kembali
    }
  }

  Future<void> _fallbackPickGallery() async { // proses yang menunggu hasil dari server atau perangkat
    _stopTracks(); // jalankan perintah ini
    final picked = await pickPlatformImageDataUri(preferCamera: false); // siapkan variabel picked
    if (mounted) { // cek kondisi sebelum lanjut
      Navigator.pop(context, picked); // tutup halaman ini dan kembali
    }
  }

  @override // ubah fungsi bawaan
  void dispose() { // bersihkan memori pas halaman ditutup
    _stopTracks(); // jalankan perintah ini
    super.dispose(); // jalankan pembersihan halaman
  }

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    return Dialog( // kirim hasil baliknya
      backgroundColor: const Color(0xFF1B110E), // isi nilai untuk backgroundColor
      insetPadding: const EdgeInsets.all(16), // isi nilai untuk insetPadding
      shape: RoundedRectangleBorder( // isi nilai untuk shape
        borderRadius: BorderRadius.circular(TaniSewaRadius.lg), // bikin sudut kotak agak melengkung
      ),
      clipBehavior: Clip.antiAlias, // isi nilai untuk clipBehavior
      child: ConstrainedBox( // komponen tunggal di dalamnya
        constraints: const BoxConstraints(maxWidth: 420), // isi nilai untuk constraints
        child: Column( // susun ke bawah (atas ke bawah)
          mainAxisSize: MainAxisSize.min, // isi nilai untuk mainAxisSize
          children: [ // isi komponen di dalamnya
            // Header
            Padding( // beri jarak di sekeliling isi
              padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                horizontal: TaniSewaSpacing.gutterMd, // isi nilai untuk horizontal
                vertical: TaniSewaSpacing.gutterSm, // isi nilai untuk vertical
              ),
              child: Row( // susun ke samping (kiri ke kanan)
                children: [ // isi komponen di dalamnya
                  const Icon( // siapkan variabel data
                    Icons.photo_camera_rounded, // jalankan perintah ini
                    color: Colors.white, // atur warna
                    size: 20, // isi nilai untuk size
                  ),
                  const SizedBox(width: 8), // siapkan variabel data
                  const Expanded( // siapkan variabel data
                    child: Text( // tulisan yang tampil di layar
                      'Kamera Langsung', // teks yang dikirim atau ditampilkan
                      style: TextStyle( // atur bentuk, ukuran, dan warna tulisan
                        fontFamily: TaniSewaTextStyles.fontInstrument, // isi nilai untuk fontFamily
                        fontSize: 16, // isi nilai untuk fontSize
                        fontWeight: FontWeight.w600, // isi nilai untuk fontWeight
                        color: Colors.white, // atur warna
                      ),
                    ),
                  ),
                  IconButton( // jalankan perintah ini
                    tooltip: 'Putar Kamera (Depan / Belakang)', // isi nilai untuk tooltip
                    icon: const Icon( // gambar ikon
                      Icons.cameraswitch_outlined, // jalankan perintah ini
                      color: Colors.white, // atur warna
                    ),
                    onPressed: _initializing // aksi saat tombol ditekan atau diubah
                        ? null // jalankan perintah ini
                        : () { // isi nilai untuk 
                            _useFrontCamera = !_useFrontCamera; // jalankan perintah ini
                            _startCamera(); // jalankan perintah ini
                          },
                  ),
                  IconButton( // jalankan perintah ini
                    tooltip: 'Tutup', // isi nilai untuk tooltip
                    icon: const Icon(Icons.close_rounded, color: Colors.white), // gambar ikon
                    onPressed: () { // aksi saat tombol ditekan atau diubah
                      _stopTracks(); // jalankan perintah ini
                      Navigator.pop(context); // tutup halaman ini dan kembali
                    },
                  ),
                ],
              ),
            ),

            // Live Viewfinder Area
            AspectRatio( // jalankan perintah ini
              aspectRatio: 4 / 3, // isi nilai untuk aspectRatio
              child: Stack( // komponen tunggal di dalamnya
                fit: StackFit.expand, // isi nilai untuk fit
                children: [ // isi komponen di dalamnya
                  HtmlElementView(viewType: _viewType), // isi nilai untuk HtmlElementView(viewType
                  if (_initializing) // cek kondisi sebelum lanjut
                    Container( // kotak pembungkus tampilan
                      color: const Color(0xFF150C09), // atur warna
                      alignment: Alignment.center, // isi nilai untuk alignment
                      child: const Column( // susun ke bawah (atas ke bawah)
                        mainAxisSize: MainAxisSize.min, // isi nilai untuk mainAxisSize
                        children: [ // isi komponen di dalamnya
                          CircularProgressIndicator(color: Colors.white), // atur warna
                          SizedBox(height: 12), // kasih jarak spasi antar elemen
                          Text( // tulisan yang tampil di layar
                            'Membuka kamera perangkat...', // teks yang dikirim atau ditampilkan
                            style: TextStyle(color: Colors.white70), // atur bentuk, ukuran, dan warna tulisan
                          ),
                        ],
                      ),
                    ),
                  if (_errorMessage != null) // cek kalau datanya sudah ada
                    Container( // kotak pembungkus tampilan
                      color: const Color(0xFF150C09), // atur warna
                      padding: const EdgeInsets.all(20), // atur jarak di dalam kotak
                      alignment: Alignment.center, // isi nilai untuk alignment
                      child: Column( // susun ke bawah (atas ke bawah)
                        mainAxisSize: MainAxisSize.min, // isi nilai untuk mainAxisSize
                        children: [ // isi komponen di dalamnya
                          const Icon( // siapkan variabel data
                            Icons.videocam_off_outlined, // jalankan perintah ini
                            color: Color(0xFFFFB4AB), // atur warna
                            size: 40, // isi nilai untuk size
                          ),
                          const SizedBox(height: 10), // siapkan variabel data
                          Text( // tulisan yang tampil di layar
                            _errorMessage!, // jalankan perintah ini
                            textAlign: TextAlign.center, // isi nilai untuk textAlign
                            style: const TextStyle( // atur bentuk, ukuran, dan warna tulisan
                              color: Colors.white, // atur warna
                              fontSize: 13, // isi nilai untuk fontSize
                            ),
                          ),
                          const SizedBox(height: 14), // siapkan variabel data
                          Wrap( // jalankan perintah ini
                            spacing: 8, // isi nilai untuk spacing
                            runSpacing: 8, // isi nilai untuk runSpacing
                            alignment: WrapAlignment.center, // isi nilai untuk alignment
                            children: [ // isi komponen di dalamnya
                              OutlinedButton.icon( // jalankan perintah ini
                                onPressed: _startCamera, // aksi saat tombol ditekan atau diubah
                                icon: const Icon( // gambar ikon
                                  Icons.refresh_rounded, // jalankan perintah ini
                                  size: 16, // isi nilai untuk size
                                  color: Colors.white, // atur warna
                                ),
                                label: const Text( // tulisan yang tampil di layar
                                  'Coba Lagi', // teks yang dikirim atau ditampilkan
                                  style: TextStyle(color: Colors.white), // atur bentuk, ukuran, dan warna tulisan
                                ),
                              ),
                              FilledButton.icon( // jalankan perintah ini
                                style: FilledButton.styleFrom( // atur bentuk, ukuran, dan warna tulisan
                                  backgroundColor: TaniSewaColors.primary, // isi nilai untuk backgroundColor
                                ),
                                onPressed: _fallbackPickGallery, // aksi saat tombol ditekan atau diubah
                                icon: const Icon( // gambar ikon
                                  Icons.photo_library_outlined, // jalankan perintah ini
                                  size: 16, // isi nilai untuk size
                                ),
                                label: const Text('Pilih File'), // tulisan yang tampil di layar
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
            Padding( // beri jarak di sekeliling isi
              padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
              child: Row( // susun ke samping (kiri ke kanan)
                children: [ // isi komponen di dalamnya
                  Expanded( // isi sisa ruang yang masih kosong
                    child: OutlinedButton( // komponen tunggal di dalamnya
                      style: OutlinedButton.styleFrom( // atur bentuk, ukuran, dan warna tulisan
                        foregroundColor: Colors.white, // isi nilai untuk foregroundColor
                        side: const BorderSide(color: Colors.white38), // atur warna
                        padding: const EdgeInsets.symmetric(vertical: 12), // atur jarak di dalam kotak
                      ),
                      onPressed: () { // aksi saat tombol ditekan atau diubah
                        _stopTracks(); // jalankan perintah ini
                        Navigator.pop(context); // tutup halaman ini dan kembali
                      },
                      child: const Text('Batal'), // tulisan yang tampil di layar
                    ),
                  ),
                  const SizedBox(width: TaniSewaSpacing.gutterMd), // siapkan variabel data
                  Expanded( // isi sisa ruang yang masih kosong
                    flex: 2, // isi nilai untuk flex
                    child: FilledButton.icon( // komponen tunggal di dalamnya
                      style: FilledButton.styleFrom( // atur bentuk, ukuran, dan warna tulisan
                        backgroundColor: TaniSewaColors.primary, // isi nilai untuk backgroundColor
                        padding: const EdgeInsets.symmetric(vertical: 12), // atur jarak di dalam kotak
                      ),
                      onPressed: (_initializing || _errorMessage != null) // aksi saat tombol ditekan atau diubah
                          ? null // jalankan perintah ini
                          : _captureFrame, // isi nilai untuk 
                      icon: const Icon(Icons.camera_alt_rounded), // gambar ikon
                      label: const Text('Ambil Foto'), // tulisan yang tampil di layar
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
