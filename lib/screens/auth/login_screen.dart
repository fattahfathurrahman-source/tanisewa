part of 'auth_screens.dart'; // Bagian dari file induknya agar bisa berbagi helper & import

// ============================================================================
// Halaman Login: masuk sebagai Penyewa atau Admin serta setting URL server.
// ============================================================================

class LoginScreen extends StatefulWidget { // Definisi class LoginScreen
  const LoginScreen({super.key}); // Inisialisasi nilai variabel

  @override // Menimpa (override) method bawaan class induk
  State<LoginScreen> createState() => _LoginScreenState(); // Eksekusi pernyataan/properti program
}

class _LoginScreenState extends State<LoginScreen> { // Definisi class _LoginScreenState
  final TextEditingController _emailCtrl = TextEditingController(); // Inisialisasi nilai _emailCtrl
  final TextEditingController _passwordCtrl = TextEditingController(); // Inisialisasi nilai _passwordCtrl
  bool _remember = true; // Eksekusi pernyataan/properti program
  bool _obscure = true; // Eksekusi pernyataan/properti program
  String? _errorMsg; // Eksekusi pernyataan/properti program

  @override // Menimpa (override) method bawaan class induk
  void dispose() { // Membersihkan controller/timer saat halaman ditutup
    _emailCtrl.dispose(); // Bebaskan memori controller/timer
    _passwordCtrl.dispose(); // Bebaskan memori controller/timer
    super.dispose(); // Jalankan pembersihan bawaan State
  }

  /// Memvalidasi input form login lalu mengirim email & password ke server.
  Future<void> _submitLogin({String? expectedRole}) async { // Fungsi asynchronous yang mengembalikan Future
    final email = _emailCtrl.text.trim(); // Ambil email dan hapus spasi berlebih
    final password = _passwordCtrl.text; // Ambil password yang diketik user
    if (email.isEmpty || password.isEmpty) { // Pengecekan kondisi percabangan
      setState(() => _errorMsg = 'Email dan password wajib diisi.'); // Tampilkan pesan error jika kosong
      return; // Eksekusi pernyataan/properti program
    }

    setState(() => _errorMsg = null); // Reset pesan error sebelum request ke server
    final state = TaniSewaScope.of(context); // Ambil state global aplikasi
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      final user = await state.login( // Kirim kredensial login ke API (XAMPP / Supabase)
        email: email, // Eksekusi pernyataan/properti program
        password: password, // Eksekusi pernyataan/properti program
        expectedRole: expectedRole, // Pastikan role akun sesuai tombol (Penyewa / Admin)
        remember: _remember, // Simpan sesi agar tetap login saat aplikasi dibuka lagi
      );
      if (!mounted) return; // Pengecekan kondisi percabangan
      Navigator.pushReplacementNamed( // Arahkan ke halaman utama sesuai role user
        context, // Eksekusi pernyataan/properti program
        user.role == UserRole.admin // Eksekusi pernyataan/properti program
            ? TaniSewaRoutes.admin // Eksekusi pernyataan/properti program
            : TaniSewaRoutes.katalog, // Eksekusi pernyataan/properti program
      );
    } on ApiException catch (e) { // Tangani error jika proses di dalam try gagal
      if (!mounted) return; // Pengecekan kondisi percabangan
      setState(() => _errorMsg = e.message); // Tampilkan pesan gagal dari server
    } catch (e) { // Tangani error jika proses di dalam try gagal
      if (!mounted) return; // Pengecekan kondisi percabangan
      setState(() => _errorMsg = e.toString()); // Perbarui state lokal dan gambar ulang tampilan layar
    }
  }

  Future<void> _openServerSettingsDialog() async { // Fungsi asynchronous yang mengembalikan Future
    final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState
    final urlCtrl = TextEditingController(text: state.apiBaseUrl); // Inisialisasi nilai urlCtrl
    String? statusInfo; // Eksekusi pernyataan/properti program
    bool? statusOk; // Eksekusi pernyataan/properti program
    bool testing = false; // Eksekusi pernyataan/properti program

    await showDialog<void>( // Tampilkan jendela pop-up dialog konfirmasi/input
      context: context, // Eksekusi pernyataan/properti program
      builder: (ctx) => StatefulBuilder( // Eksekusi pernyataan/properti program
        builder: (ctx, setDialogState) => AlertDialog( // Eksekusi pernyataan/properti program
          backgroundColor: TaniSewaColors.surfaceContainerLowest, // Eksekusi pernyataan/properti program
          title: Text( // Tampilkan widget teks di layar
            'Koneksi Server XAMPP', // Eksekusi pernyataan/properti program
            style: TaniSewaTextStyles.titleLg, // Pengaturan gaya huruf, ukuran, dan warna teks
          ),
          content: Column( // Susun widget anak secara vertikal (atas ke bawah)
            mainAxisSize: MainAxisSize.min, // Eksekusi pernyataan/properti program
            crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
            children: [ // Daftar widget anak di dalam tata letak ini
              Text( // Tampilkan widget teks di layar
                'URL API Apache XAMPP (gunakan localhost untuk Web/Windows, 10.0.2.2 untuk Android Emulator, atau IP Wi-Fi laptop untuk HP fisik):', // Eksekusi pernyataan/properti program
                style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                  color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                  fontWeight: FontWeight.w500, // Eksekusi pernyataan/properti program
                ),
              ),
              const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
              TextField( // Kolom input teks yang dapat diketik pengguna
                controller: urlCtrl, // Hubungkan input dengan controller teks
                style: TaniSewaTextStyles.monoMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                decoration: const InputDecoration( // Pengaturan tampilan dekorasi/border
                  hintText: 'http://localhost/tanisewa_api', // Eksekusi pernyataan/properti program
                ),
              ),
              const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
              if (statusInfo != null) // Pengecekan kondisi percabangan
                Container( // Wadah pembungkus dengan padding, warna latar, atau border
                  width: double.infinity, // Pengaturan ukuran lebar/tinggi elemen
                  padding: const EdgeInsets.all(TaniSewaSpacing.gutterSm), // Pengaturan jarak isi di dalam elemen
                  decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                    color: statusOk == true // Pengaturan warna elemen
                        ? TaniSewaColors.successContainer // Eksekusi pernyataan/properti program
                        : TaniSewaColors.errorContainer, // Eksekusi pernyataan/properti program
                    borderRadius: BorderRadius.circular(TaniSewaRadius.sm), // Pembulatan sudut kotak
                  ),
                  child: Text( // Tampilkan widget teks di layar
                    statusInfo!, // Eksekusi pernyataan/properti program
                    style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                      color: statusOk == true // Pengaturan warna elemen
                          ? TaniSewaColors.onSuccessContainer // Eksekusi pernyataan/properti program
                          : TaniSewaColors.onErrorContainer, // Eksekusi pernyataan/properti program
                    ),
                  ),
                ),
            ],
          ),
          actions: [ // Eksekusi pernyataan/properti program
            TextButton( // Eksekusi pernyataan/properti program
              onPressed: testing // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                  ? null // Eksekusi pernyataan/properti program
                  : () async { // Eksekusi pernyataan/properti program
                      setDialogState(() { // Eksekusi pernyataan/properti program
                        testing = true; // Eksekusi pernyataan/properti program
                        statusInfo = null; // Eksekusi pernyataan/properti program
                      });
                      await state.updateServerBaseUrl(urlCtrl.text); // Tunggu proses asynchronous hingga selesai
                      try { // Blok eksekusi yang dijaga agar error bisa ditangani
                        final res = await state.testServerConnection(); // Inisialisasi nilai res
                        final tables = // Inisialisasi nilai tables
                            (res['tables'] as List<dynamic>? ?? []).length; // Eksekusi pernyataan/properti program
                        setDialogState(() { // Eksekusi pernyataan/properti program
                          testing = false; // Eksekusi pernyataan/properti program
                          statusOk = true; // Eksekusi pernyataan/properti program
                          statusInfo = // Eksekusi pernyataan/properti program
                              'Terhubung ke MySQL "${res['database']}" ($tables tabel aktif).'; // Eksekusi pernyataan/properti program
                        });
                      } catch (e) { // Tangani error jika proses di dalam try gagal
                        setDialogState(() { // Eksekusi pernyataan/properti program
                          testing = false; // Eksekusi pernyataan/properti program
                          statusOk = false; // Eksekusi pernyataan/properti program
                          statusInfo = e.toString(); // Eksekusi pernyataan/properti program
                        });
                      }
                    },
              child: Text(testing ? 'Menguji...' : 'Tes Koneksi'), // Tampilkan widget teks di layar
            ),
            FilledButton( // Eksekusi pernyataan/properti program
              style: FilledButton.styleFrom( // Pengaturan gaya huruf, ukuran, dan warna teks
                backgroundColor: TaniSewaColors.primary, // Eksekusi pernyataan/properti program
              ),
              onPressed: () async { // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                await state.updateServerBaseUrl(urlCtrl.text); // Tunggu proses asynchronous hingga selesai
                try { // Blok eksekusi yang dijaga agar error bisa ditangani
                  await state.refreshKatalog(); // Tunggu proses asynchronous hingga selesai
                } catch (_) {} // Tangani error jika proses di dalam try gagal
                if (ctx.mounted) Navigator.pop(ctx); // Pengecekan kondisi percabangan
              },
              child: const Text('Simpan'), // Tampilkan widget teks di layar
            ),
          ],
        ),
      ),
    );
  }

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState

    return TaniSewaMobileShell( // Kembalikan kerangka tata letak utama aplikasi mobile
      header: Container( // Wadah pembungkus dengan padding, warna latar, atau border
        padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
          horizontal: TaniSewaSpacing.pageMargin, // Eksekusi pernyataan/properti program
          vertical: TaniSewaSpacing.gutterSm, // Eksekusi pernyataan/properti program
        ),
        alignment: Alignment.centerRight, // Eksekusi pernyataan/properti program
        child: TextButton.icon( // Widget anak di dalam pembungkus ini
          onPressed: _openServerSettingsDialog, // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
          icon: Icon( // Tampilkan ikon Material di layar
            Icons.dns_outlined, // Eksekusi pernyataan/properti program
            size: 16, // Eksekusi pernyataan/properti program
            color: TaniSewaColors.primary, // Pengaturan warna elemen
          ),
          label: Text( // Tampilkan widget teks di layar
            'Server XAMPP', // Eksekusi pernyataan/properti program
            style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
              color: TaniSewaColors.primary, // Pengaturan warna elemen
            ),
          ),
        ),
      ),
      centerVertically: true, // Eksekusi pernyataan/properti program
      body: Column( // Susun widget anak secara vertikal (atas ke bawah)
        mainAxisSize: MainAxisSize.min, // Eksekusi pernyataan/properti program
        children: [ // Daftar widget anak di dalam tata letak ini
          const TaniSewaBrandLogo(), // Inisialisasi nilai variabel
          const SizedBox(height: TaniSewaSpacing.gutterXl), // Inisialisasi nilai variabel
          Container( // Wadah pembungkus dengan padding, warna latar, atau border
            padding: const EdgeInsets.all(TaniSewaSpacing.gutterLg), // Pengaturan jarak isi di dalam elemen
            decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
              color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
              borderRadius: BorderRadius.circular(TaniSewaRadius.lg), // Pembulatan sudut kotak
              border: Border.all(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
            ),
            child: Column( // Susun widget anak secara vertikal (atas ke bawah)
              crossAxisAlignment: CrossAxisAlignment.stretch, // Pengaturan perataan posisi elemen anak
              children: [ // Daftar widget anak di dalam tata letak ini
                _AuthSegmentedSwitcher( // Eksekusi pernyataan/properti program
                  isLoginActive: true, // Eksekusi pernyataan/properti program
                  onTapLogin: () {}, // Eksekusi pernyataan/properti program
                  onTapRegister: () => Navigator.pushReplacementNamed( // Pindah halaman dan ganti halaman saat ini dari riwayat
                    context, // Eksekusi pernyataan/properti program
                    TaniSewaRoutes.register, // Eksekusi pernyataan/properti program
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterLg), // Inisialisasi nilai variabel
                if (_errorMsg != null) ...[ // Pengecekan kondisi percabangan
                  Container( // Wadah pembungkus dengan padding, warna latar, atau border
                    padding: const EdgeInsets.all(TaniSewaSpacing.gutterSm), // Pengaturan jarak isi di dalam elemen
                    decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                      color: TaniSewaColors.errorContainer, // Pengaturan warna elemen
                      borderRadius: BorderRadius.circular(TaniSewaRadius.def), // Pembulatan sudut kotak
                    ),
                    child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
                      children: [ // Daftar widget anak di dalam tata letak ini
                        Icon( // Tampilkan ikon Material di layar
                          Icons.error_outline_rounded, // Eksekusi pernyataan/properti program
                          size: 18, // Eksekusi pernyataan/properti program
                          color: TaniSewaColors.onErrorContainer, // Pengaturan warna elemen
                        ),
                        const SizedBox(width: 8), // Inisialisasi nilai variabel
                        Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                          child: Text( // Tampilkan widget teks di layar
                            _errorMsg!, // Eksekusi pernyataan/properti program
                            style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                              color: TaniSewaColors.onErrorContainer, // Pengaturan warna elemen
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel
                ],
                _LabeledField( // Eksekusi pernyataan/properti program
                  label: 'Email', // Teks label yang ditampilkan pada komponen
                  labelStyle: TaniSewaTextStyles.labelLg, // Eksekusi pernyataan/properti program
                  child: TextField( // Kolom input teks yang dapat diketik pengguna
                    controller: _emailCtrl, // Hubungkan input dengan controller teks
                    keyboardType: TextInputType.emailAddress, // Eksekusi pernyataan/properti program
                    textInputAction: TextInputAction.next, // Eksekusi pernyataan/properti program
                    style: TaniSewaTextStyles.bodyMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                    decoration: const InputDecoration( // Pengaturan tampilan dekorasi/border
                      hintText: 'nama@email.com', // Eksekusi pernyataan/properti program
                    ),
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel
                _LabeledField( // Eksekusi pernyataan/properti program
                  label: 'Password', // Teks label yang ditampilkan pada komponen
                  labelStyle: TaniSewaTextStyles.labelLg, // Eksekusi pernyataan/properti program
                  child: TextField( // Kolom input teks yang dapat diketik pengguna
                    controller: _passwordCtrl, // Hubungkan input dengan controller teks
                    obscureText: _obscure, // Eksekusi pernyataan/properti program
                    onSubmitted: (_) => _submitLogin(), // Eksekusi pernyataan/properti program
                    style: TaniSewaTextStyles.bodyMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                    decoration: InputDecoration( // Pengaturan tampilan dekorasi/border
                      hintText: 'Masukkan password akun', // Eksekusi pernyataan/properti program
                      suffixIcon: IconButton( // Eksekusi pernyataan/properti program
                        icon: Icon( // Tampilkan ikon Material di layar
                          _obscure // Eksekusi pernyataan/properti program
                              ? Icons.visibility_off_outlined // Eksekusi pernyataan/properti program
                              : Icons.visibility_outlined, // Eksekusi pernyataan/properti program
                          size: 18, // Eksekusi pernyataan/properti program
                          color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                        ),
                        onPressed: () => // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                            setState(() => _obscure = !_obscure), // Perbarui state lokal dan gambar ulang tampilan layar
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                Row( // Susun widget anak secara horizontal (kiri ke kanan)
                  children: [ // Daftar widget anak di dalam tata letak ini
                    SizedBox( // Beri jarak/ukuran spasi tetap antar elemen
                      width: 24, // Pengaturan ukuran lebar/tinggi elemen
                      height: 24, // Pengaturan ukuran lebar/tinggi elemen
                      child: Checkbox( // Widget anak di dalam pembungkus ini
                        value: _remember, // Eksekusi pernyataan/properti program
                        onChanged: (v) => // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                            setState(() => _remember = v ?? true), // Perbarui state lokal dan gambar ulang tampilan layar
                      ),
                    ),
                    const SizedBox(width: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                    GestureDetector( // Eksekusi pernyataan/properti program
                      onTap: () => setState(() => _remember = !_remember), // Perbarui state lokal dan gambar ulang tampilan layar
                      child: Text( // Tampilkan widget teks di layar
                        'Simpan sesi login', // Eksekusi pernyataan/properti program
                        style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                          color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel
                TaniSewaPrimaryButton( // Tombol aksi utama berwarna primer TaniSewa
                  label: 'Masuk sebagai Penyewa', // Teks label yang ditampilkan pada komponen
                  loading: state.isBusy, // Eksekusi pernyataan/properti program
                  onTap: () => _submitLogin(expectedRole: 'penyewa'), // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                TaniSewaSecondaryButton( // Tombol aksi sekunder dengan garis tepi
                  icon: Icons.admin_panel_settings_outlined, // Ikon pendukung pada komponen
                  label: 'Masuk sebagai Admin', // Teks label yang ditampilkan pada komponen
                  onTap: state.isBusy // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                      ? null // Eksekusi pernyataan/properti program
                      : () => _submitLogin(expectedRole: 'admin'), // Eksekusi pernyataan/properti program
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Real Registration Screen (`/register`) inserting into XAMPP MySQL `users`.
