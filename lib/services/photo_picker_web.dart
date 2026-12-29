import 'dart:async'; // Import pustaka/modul dart:async
import 'dart:js_interop'; // Import pustaka/modul dart:js_interop
import 'dart:ui_web' as ui_web; // Import pustaka/modul dart:ui_web

import 'package:flutter/material.dart'; // Import pustaka/modul package:flutter/material.dart
import 'package:web/web.dart' as web; // Import pustaka/modul package:web/web.dart

import '../theme/tanisewa_theme.dart'; // Import pustaka/modul ../theme/tanisewa_theme.dart

Future<String?> pickPlatformImageDataUri({bool preferCamera = false}) async { // Fungsi asynchronous yang mengembalikan Future
  final completer = Completer<String?>(); // Inisialisasi nilai completer
  final input = web.HTMLInputElement() // Inisialisasi nilai input
    ..type = 'file' // Eksekusi pernyataan/properti program
    ..accept = 'image/*'; // Eksekusi pernyataan/properti program
  if (preferCamera) { // Pengecekan kondisi percabangan
    input.setAttribute('capture', 'environment'); // Eksekusi pernyataan/properti program
  }

  input.onchange = ((web.Event _) { // Eksekusi pernyataan/properti program
    final files = input.files; // Inisialisasi nilai files
    if (files == null || files.length == 0) { // Pengecekan kondisi percabangan
      if (!completer.isCompleted) completer.complete(null); // Pengecekan kondisi percabangan
      return; // Eksekusi pernyataan/properti program
    }
    final file = files.item(0); // Inisialisasi nilai file
    if (file == null) { // Pengecekan kondisi percabangan
      if (!completer.isCompleted) completer.complete(null); // Pengecekan kondisi percabangan
      return; // Eksekusi pernyataan/properti program
    }
    final reader = web.FileReader(); // Inisialisasi nilai reader
    reader.onload = ((web.Event _) { // Eksekusi pernyataan/properti program
      final res = reader.result; // Inisialisasi nilai res
      if (!completer.isCompleted) { // Pengecekan kondisi percabangan
        completer.complete(res?.dartify()?.toString()); // Eksekusi pernyataan/properti program
      }
    }).toJS; // Eksekusi pernyataan/properti program
    reader.onerror = ((web.Event _) { // Eksekusi pernyataan/properti program
      if (!completer.isCompleted) completer.complete(null); // Pengecekan kondisi percabangan
    }).toJS; // Eksekusi pernyataan/properti program
    reader.readAsDataURL(file); // Eksekusi pernyataan/properti program
  }).toJS; // Eksekusi pernyataan/properti program

  input.click(); // Eksekusi pernyataan/properti program
  return completer.future.timeout( // Kembalikan hasil widget/nilai dari fungsi ini
    const Duration(minutes: 2), // Inisialisasi nilai variabel
    onTimeout: () => null, // Eksekusi pernyataan/properti program
  );
}

Future<String?> openPlatformLiveCamera(BuildContext context) { // Fungsi asynchronous yang mengembalikan Future
  return showDialog<String>( // Tampilkan jendela pop-up dialog konfirmasi/input
    context: context, // Eksekusi pernyataan/properti program
    barrierDismissible: false, // Eksekusi pernyataan/properti program
    builder: (_) => const _WebLiveCameraDialog(), // Eksekusi pernyataan/properti program
  );
}

class _WebLiveCameraDialog extends StatefulWidget { // Definisi class _WebLiveCameraDialog
  const _WebLiveCameraDialog(); // Inisialisasi nilai variabel

  @override // Menimpa (override) method bawaan class induk
  State<_WebLiveCameraDialog> createState() => _WebLiveCameraDialogState(); // Eksekusi pernyataan/properti program
}

class _WebLiveCameraDialogState extends State<_WebLiveCameraDialog> { // Definisi class _WebLiveCameraDialogState
  static int _viewCounter = 0; // Eksekusi pernyataan/properti program

  late final String _viewType; // Eksekusi pernyataan/properti program
  late final web.HTMLVideoElement _videoElement; // Eksekusi pernyataan/properti program
  web.MediaStream? _stream; // Eksekusi pernyataan/properti program

  bool _initializing = true; // Eksekusi pernyataan/properti program
  bool _useFrontCamera = false; // Eksekusi pernyataan/properti program
  String? _errorMessage; // Eksekusi pernyataan/properti program

  @override // Menimpa (override) method bawaan class induk
  void initState() { // Dipanggil sekali saat halaman pertama kali dibuka
    super.initState(); // Jalankan inisialisasi bawaan State
    _viewCounter++; // Eksekusi pernyataan/properti program
    _viewType = 'tanisewa-live-camera-$_viewCounter'; // Eksekusi pernyataan/properti program
    _videoElement = web.HTMLVideoElement() // Eksekusi pernyataan/properti program
      ..autoplay = true // Eksekusi pernyataan/properti program
      ..muted = true // Eksekusi pernyataan/properti program
      ..setAttribute('playsinline', 'true') // Eksekusi pernyataan/properti program
      ..style.width = '100%' // Eksekusi pernyataan/properti program
      ..style.height = '100%' // Eksekusi pernyataan/properti program
      ..style.objectFit = 'cover' // Eksekusi pernyataan/properti program
      ..style.backgroundColor = '#150C09'; // Eksekusi pernyataan/properti program

    ui_web.platformViewRegistry.registerViewFactory( // Eksekusi pernyataan/properti program
      _viewType, // Eksekusi pernyataan/properti program
      (int viewId) => _videoElement, // Eksekusi pernyataan/properti program
    );

    _startCamera(); // Eksekusi pernyataan/properti program
  }

  Future<void> _startCamera() async { // Fungsi asynchronous yang mengembalikan Future
    _stopTracks(); // Eksekusi pernyataan/properti program
    setState(() { // Perbarui state lokal dan gambar ulang tampilan layar
      _initializing = true; // Eksekusi pernyataan/properti program
      _errorMessage = null; // Eksekusi pernyataan/properti program
    });

    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      final facing = _useFrontCamera ? 'user' : 'environment'; // Inisialisasi nilai facing
      final videoConstraints = <String, Object?>{ // Inisialisasi nilai videoConstraints
        'facingMode': {'ideal': facing}, // Eksekusi pernyataan/properti program
        'width': {'ideal': 1280}, // Eksekusi pernyataan/properti program
        'height': {'ideal': 720}, // Eksekusi pernyataan/properti program
      }.jsify(); // Eksekusi pernyataan/properti program

      web.MediaStream? stream; // Eksekusi pernyataan/properti program
      try { // Blok eksekusi yang dijaga agar error bisa ditangani
        stream = await web.window.navigator.mediaDevices // Eksekusi pernyataan/properti program
            .getUserMedia( // Eksekusi pernyataan/properti program
              web.MediaStreamConstraints( // Eksekusi pernyataan/properti program
                video: videoConstraints ?? true.toJS, // Eksekusi pernyataan/properti program
                audio: false.toJS, // Eksekusi pernyataan/properti program
              ),
            )
            .toDart; // Eksekusi pernyataan/properti program
      } catch (_) { // Tangani error jika proses di dalam try gagal
        // Fallback to any available camera if facingMode constraint isn't supported
        stream = await web.window.navigator.mediaDevices // Eksekusi pernyataan/properti program
            .getUserMedia( // Eksekusi pernyataan/properti program
              web.MediaStreamConstraints( // Eksekusi pernyataan/properti program
                video: true.toJS, // Eksekusi pernyataan/properti program
                audio: false.toJS, // Eksekusi pernyataan/properti program
              ),
            )
            .toDart; // Eksekusi pernyataan/properti program
      }

      if (!mounted) { // Pengecekan kondisi percabangan
        _stopStream(stream); // Eksekusi pernyataan/properti program
        return; // Eksekusi pernyataan/properti program
      }

      _stream = stream; // Eksekusi pernyataan/properti program
      _videoElement.srcObject = stream; // Eksekusi pernyataan/properti program
      try { // Blok eksekusi yang dijaga agar error bisa ditangani
        await _videoElement.play().toDart; // Tunggu proses asynchronous hingga selesai
      } catch (_) {} // Tangani error jika proses di dalam try gagal

      if (mounted) { // Pengecekan kondisi percabangan
        setState(() { // Perbarui state lokal dan gambar ulang tampilan layar
          _initializing = false; // Eksekusi pernyataan/properti program
          _errorMessage = null; // Eksekusi pernyataan/properti program
        });
      }
    } catch (e) { // Tangani error jika proses di dalam try gagal
      if (!mounted) return; // Pengecekan kondisi percabangan
      setState(() { // Perbarui state lokal dan gambar ulang tampilan layar
        _initializing = false; // Eksekusi pernyataan/properti program
        _errorMessage = // Eksekusi pernyataan/properti program
            'Kamera tidak dapat diakses. Pastikan izin kamera di browser Chrome/Edge sudah diizinkan dan perangkat memiliki kamera.'; // Eksekusi pernyataan/properti program
      });
    }
  }

  void _stopTracks() { // Eksekusi pernyataan/properti program
    _stopStream(_stream); // Eksekusi pernyataan/properti program
    _stream = null; // Eksekusi pernyataan/properti program
    _videoElement.srcObject = null; // Eksekusi pernyataan/properti program
  }

  void _stopStream(web.MediaStream? stream) { // Eksekusi pernyataan/properti program
    if (stream == null) return; // Pengecekan kondisi percabangan
    final tracks = stream.getTracks().toDart; // Inisialisasi nilai tracks
    for (final track in tracks) { // Perulangan untuk memproses setiap item dalam daftar
      track.stop(); // Eksekusi pernyataan/properti program
    }
  }

  void _captureFrame() { // Eksekusi pernyataan/properti program
    final width = _videoElement.videoWidth; // Inisialisasi nilai width
    final height = _videoElement.videoHeight; // Inisialisasi nilai height
    if (width <= 0 || height <= 0) { // Pengecekan kondisi percabangan
      ScaffoldMessenger.of(context).showSnackBar( // Tampilkan notifikasi pesan singkat (SnackBar) di bawah layar
        const SnackBar(content: Text('Kamera belum siap, coba sesaat lagi.')), // Inisialisasi nilai variabel
      );
      return; // Eksekusi pernyataan/properti program
    }

    final canvas = web.HTMLCanvasElement() // Inisialisasi nilai canvas
      ..width = width // Eksekusi pernyataan/properti program
      ..height = height; // Eksekusi pernyataan/properti program
    final ctx = canvas.getContext('2d') as web.CanvasRenderingContext2D?; // Inisialisasi nilai ctx
    if (ctx == null) return; // Pengecekan kondisi percabangan

    ctx.drawImage(_videoElement, 0, 0, width.toDouble(), height.toDouble()); // Eksekusi pernyataan/properti program
    final dataUrl = canvas.toDataURL('image/jpeg', 0.9.toJS); // Inisialisasi nilai dataUrl

    _stopTracks(); // Eksekusi pernyataan/properti program
    if (mounted) { // Pengecekan kondisi percabangan
      Navigator.pop(context, dataUrl); // Tutup halaman/dialog ini dan kembali ke halaman sebelumnya
    }
  }

  Future<void> _fallbackPickGallery() async { // Fungsi asynchronous yang mengembalikan Future
    _stopTracks(); // Eksekusi pernyataan/properti program
    final picked = await pickPlatformImageDataUri(preferCamera: false); // Inisialisasi nilai picked
    if (mounted) { // Pengecekan kondisi percabangan
      Navigator.pop(context, picked); // Tutup halaman/dialog ini dan kembali ke halaman sebelumnya
    }
  }

  @override // Menimpa (override) method bawaan class induk
  void dispose() { // Membersihkan controller/timer saat halaman ditutup
    _stopTracks(); // Eksekusi pernyataan/properti program
    super.dispose(); // Jalankan pembersihan bawaan State
  }

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    return Dialog( // Kembalikan hasil widget/nilai dari fungsi ini
      backgroundColor: const Color(0xFF1B110E), // Eksekusi pernyataan/properti program
      insetPadding: const EdgeInsets.all(16), // Eksekusi pernyataan/properti program
      shape: RoundedRectangleBorder( // Eksekusi pernyataan/properti program
        borderRadius: BorderRadius.circular(TaniSewaRadius.lg), // Pembulatan sudut kotak
      ),
      clipBehavior: Clip.antiAlias, // Eksekusi pernyataan/properti program
      child: ConstrainedBox( // Widget anak di dalam pembungkus ini
        constraints: const BoxConstraints(maxWidth: 420), // Eksekusi pernyataan/properti program
        child: Column( // Susun widget anak secara vertikal (atas ke bawah)
          mainAxisSize: MainAxisSize.min, // Eksekusi pernyataan/properti program
          children: [ // Daftar widget anak di dalam tata letak ini
            // Header
            Padding( // Beri jarak ruang di sekeliling widget anak
              padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                horizontal: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
                vertical: TaniSewaSpacing.gutterSm, // Eksekusi pernyataan/properti program
              ),
              child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
                children: [ // Daftar widget anak di dalam tata letak ini
                  const Icon( // Inisialisasi nilai variabel
                    Icons.photo_camera_rounded, // Eksekusi pernyataan/properti program
                    color: Colors.white, // Pengaturan warna elemen
                    size: 20, // Eksekusi pernyataan/properti program
                  ),
                  const SizedBox(width: 8), // Inisialisasi nilai variabel
                  const Expanded( // Inisialisasi nilai variabel
                    child: Text( // Tampilkan widget teks di layar
                      'Kamera Langsung', // Eksekusi pernyataan/properti program
                      style: TextStyle( // Pengaturan gaya huruf, ukuran, dan warna teks
                        fontFamily: TaniSewaTextStyles.fontInstrument, // Eksekusi pernyataan/properti program
                        fontSize: 16, // Eksekusi pernyataan/properti program
                        fontWeight: FontWeight.w600, // Eksekusi pernyataan/properti program
                        color: Colors.white, // Pengaturan warna elemen
                      ),
                    ),
                  ),
                  IconButton( // Eksekusi pernyataan/properti program
                    tooltip: 'Putar Kamera (Depan / Belakang)', // Eksekusi pernyataan/properti program
                    icon: const Icon( // Tampilkan ikon Material di layar
                      Icons.cameraswitch_outlined, // Eksekusi pernyataan/properti program
                      color: Colors.white, // Pengaturan warna elemen
                    ),
                    onPressed: _initializing // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                        ? null // Eksekusi pernyataan/properti program
                        : () { // Eksekusi pernyataan/properti program
                            _useFrontCamera = !_useFrontCamera; // Eksekusi pernyataan/properti program
                            _startCamera(); // Eksekusi pernyataan/properti program
                          },
                  ),
                  IconButton( // Eksekusi pernyataan/properti program
                    tooltip: 'Tutup', // Eksekusi pernyataan/properti program
                    icon: const Icon(Icons.close_rounded, color: Colors.white), // Tampilkan ikon Material di layar
                    onPressed: () { // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                      _stopTracks(); // Eksekusi pernyataan/properti program
                      Navigator.pop(context); // Tutup halaman/dialog ini dan kembali ke halaman sebelumnya
                    },
                  ),
                ],
              ),
            ),

            // Live Viewfinder Area
            AspectRatio( // Eksekusi pernyataan/properti program
              aspectRatio: 4 / 3, // Eksekusi pernyataan/properti program
              child: Stack( // Widget anak di dalam pembungkus ini
                fit: StackFit.expand, // Eksekusi pernyataan/properti program
                children: [ // Daftar widget anak di dalam tata letak ini
                  HtmlElementView(viewType: _viewType), // Eksekusi pernyataan/properti program
                  if (_initializing) // Pengecekan kondisi percabangan
                    Container( // Wadah pembungkus dengan padding, warna latar, atau border
                      color: const Color(0xFF150C09), // Pengaturan warna elemen
                      alignment: Alignment.center, // Eksekusi pernyataan/properti program
                      child: const Column( // Susun widget anak secara vertikal (atas ke bawah)
                        mainAxisSize: MainAxisSize.min, // Eksekusi pernyataan/properti program
                        children: [ // Daftar widget anak di dalam tata letak ini
                          CircularProgressIndicator(color: Colors.white), // Pengaturan warna elemen
                          SizedBox(height: 12), // Beri jarak/ukuran spasi tetap antar elemen
                          Text( // Tampilkan widget teks di layar
                            'Membuka kamera perangkat...', // Eksekusi pernyataan/properti program
                            style: TextStyle(color: Colors.white70), // Pengaturan gaya huruf, ukuran, dan warna teks
                          ),
                        ],
                      ),
                    ),
                  if (_errorMessage != null) // Pengecekan kondisi percabangan
                    Container( // Wadah pembungkus dengan padding, warna latar, atau border
                      color: const Color(0xFF150C09), // Pengaturan warna elemen
                      padding: const EdgeInsets.all(20), // Pengaturan jarak isi di dalam elemen
                      alignment: Alignment.center, // Eksekusi pernyataan/properti program
                      child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                        mainAxisSize: MainAxisSize.min, // Eksekusi pernyataan/properti program
                        children: [ // Daftar widget anak di dalam tata letak ini
                          const Icon( // Inisialisasi nilai variabel
                            Icons.videocam_off_outlined, // Eksekusi pernyataan/properti program
                            color: Color(0xFFFFB4AB), // Pengaturan warna elemen
                            size: 40, // Eksekusi pernyataan/properti program
                          ),
                          const SizedBox(height: 10), // Inisialisasi nilai variabel
                          Text( // Tampilkan widget teks di layar
                            _errorMessage!, // Eksekusi pernyataan/properti program
                            textAlign: TextAlign.center, // Eksekusi pernyataan/properti program
                            style: const TextStyle( // Pengaturan gaya huruf, ukuran, dan warna teks
                              color: Colors.white, // Pengaturan warna elemen
                              fontSize: 13, // Eksekusi pernyataan/properti program
                            ),
                          ),
                          const SizedBox(height: 14), // Inisialisasi nilai variabel
                          Wrap( // Eksekusi pernyataan/properti program
                            spacing: 8, // Eksekusi pernyataan/properti program
                            runSpacing: 8, // Eksekusi pernyataan/properti program
                            alignment: WrapAlignment.center, // Eksekusi pernyataan/properti program
                            children: [ // Daftar widget anak di dalam tata letak ini
                              OutlinedButton.icon( // Eksekusi pernyataan/properti program
                                onPressed: _startCamera, // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                                icon: const Icon( // Tampilkan ikon Material di layar
                                  Icons.refresh_rounded, // Eksekusi pernyataan/properti program
                                  size: 16, // Eksekusi pernyataan/properti program
                                  color: Colors.white, // Pengaturan warna elemen
                                ),
                                label: const Text( // Tampilkan widget teks di layar
                                  'Coba Lagi', // Eksekusi pernyataan/properti program
                                  style: TextStyle(color: Colors.white), // Pengaturan gaya huruf, ukuran, dan warna teks
                                ),
                              ),
                              FilledButton.icon( // Eksekusi pernyataan/properti program
                                style: FilledButton.styleFrom( // Pengaturan gaya huruf, ukuran, dan warna teks
                                  backgroundColor: TaniSewaColors.primary, // Eksekusi pernyataan/properti program
                                ),
                                onPressed: _fallbackPickGallery, // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                                icon: const Icon( // Tampilkan ikon Material di layar
                                  Icons.photo_library_outlined, // Eksekusi pernyataan/properti program
                                  size: 16, // Eksekusi pernyataan/properti program
                                ),
                                label: const Text('Pilih File'), // Tampilkan widget teks di layar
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
            Padding( // Beri jarak ruang di sekeliling widget anak
              padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
              child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
                children: [ // Daftar widget anak di dalam tata letak ini
                  Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                    child: OutlinedButton( // Widget anak di dalam pembungkus ini
                      style: OutlinedButton.styleFrom( // Pengaturan gaya huruf, ukuran, dan warna teks
                        foregroundColor: Colors.white, // Eksekusi pernyataan/properti program
                        side: const BorderSide(color: Colors.white38), // Pengaturan warna elemen
                        padding: const EdgeInsets.symmetric(vertical: 12), // Pengaturan jarak isi di dalam elemen
                      ),
                      onPressed: () { // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                        _stopTracks(); // Eksekusi pernyataan/properti program
                        Navigator.pop(context); // Tutup halaman/dialog ini dan kembali ke halaman sebelumnya
                      },
                      child: const Text('Batal'), // Tampilkan widget teks di layar
                    ),
                  ),
                  const SizedBox(width: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel
                  Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                    flex: 2, // Eksekusi pernyataan/properti program
                    child: FilledButton.icon( // Widget anak di dalam pembungkus ini
                      style: FilledButton.styleFrom( // Pengaturan gaya huruf, ukuran, dan warna teks
                        backgroundColor: TaniSewaColors.primary, // Eksekusi pernyataan/properti program
                        padding: const EdgeInsets.symmetric(vertical: 12), // Pengaturan jarak isi di dalam elemen
                      ),
                      onPressed: (_initializing || _errorMessage != null) // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                          ? null // Eksekusi pernyataan/properti program
                          : _captureFrame, // Eksekusi pernyataan/properti program
                      icon: const Icon(Icons.camera_alt_rounded), // Tampilkan ikon Material di layar
                      label: const Text('Ambil Foto'), // Tampilkan widget teks di layar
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
