part of 'auth_screens.dart'; // sambungkan ke file induknya

// ============================================================================
// Halaman Login: masuk sebagai Penyewa atau Admin serta setting URL server.
// ============================================================================

class LoginScreen extends StatefulWidget { // halaman LoginScreen
  const LoginScreen({super.key}); // siapkan variabel data

  @override // ubah fungsi bawaan
  State<LoginScreen> createState() => _LoginScreenState(); // jalankan perintah ini
}

class _LoginScreenState extends State<LoginScreen> { // pengatur tampilan untuk LoginScreen
  final TextEditingController _emailCtrl = TextEditingController(); // siapkan variabel _emailCtrl
  final TextEditingController _passwordCtrl = TextEditingController(); // siapkan variabel _passwordCtrl
  bool _remember = true; // jalankan perintah ini
  bool _obscure = true; // jalankan perintah ini
  String? _errorMsg; // jalankan perintah ini

  @override // ubah fungsi bawaan
  void dispose() { // bersihkan memori pas halaman ditutup
    _emailCtrl.dispose(); // hapus controller supaya memori gak penuh
    _passwordCtrl.dispose(); // hapus controller supaya memori gak penuh
    super.dispose(); // jalankan pembersihan halaman
  }

  /// Memvalidasi input form login lalu mengirim email & password ke server.
  Future<void> _submitLogin({String? expectedRole}) async { // proses yang menunggu hasil dari server atau perangkat
    final email = _emailCtrl.text.trim(); // Ambil email dan hapus spasi berlebih
    final password = _passwordCtrl.text; // Ambil password yang diketik user
    if (email.isEmpty || password.isEmpty) { // cek kalau isiannya masih kosong
      setState(() => _errorMsg = 'Email dan password wajib diisi.'); // Tampilkan pesan error jika kosong
      return; // jalankan perintah ini
    }

    setState(() => _errorMsg = null); // Reset pesan error sebelum request ke server
    final state = TaniSewaScope.of(context); // Ambil state global aplikasi
    try { // coba jalankan proses berikut
      final user = await state.login( // Kirim kredensial login ke API (XAMPP / Supabase)
        email: email, // isi nilai untuk email
        password: password, // isi nilai untuk password
        expectedRole: expectedRole, // Pastikan role akun sesuai tombol (Penyewa / Admin)
        remember: _remember, // Simpan sesi agar tetap login saat aplikasi dibuka lagi
      );
      if (!mounted) return; // pastikan halaman masih terbuka sebelum lanjut
      Navigator.pushReplacementNamed( // Arahkan ke halaman utama sesuai role user
        context, // jalankan perintah ini
        user.role == UserRole.admin // jalankan perintah ini
            ? TaniSewaRoutes.admin // jalankan perintah ini
            : TaniSewaRoutes.katalog, // isi nilai untuk 
      );
    } on ApiException catch (e) { // tangkap pesan gagalnya kalau error
      if (!mounted) return; // pastikan halaman masih terbuka sebelum lanjut
      setState(() => _errorMsg = e.message); // Tampilkan pesan gagal dari server
    } catch (e) { // tangkap pesan gagalnya kalau error
      if (!mounted) return; // pastikan halaman masih terbuka sebelum lanjut
      setState(() => _errorMsg = e.toString()); // perbarui tampilan layar dengan data baru
    }
  }

  Future<void> _openServerSettingsDialog() async { // proses yang menunggu hasil dari server atau perangkat
    final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang
    final urlCtrl = TextEditingController(text: state.apiBaseUrl); // siapkan variabel urlCtrl
    String? statusInfo; // jalankan perintah ini
    bool? statusOk; // jalankan perintah ini
    bool testing = false; // jalankan perintah ini

    await showDialog<void>( // munculkan jendela pop-up
      context: context, // isi nilai untuk context
      builder: (ctx) => StatefulBuilder( // isi nilai untuk builder
        builder: (ctx, setDialogState) => AlertDialog( // isi nilai untuk builder
          backgroundColor: TaniSewaColors.surfaceContainerLowest, // isi nilai untuk backgroundColor
          title: Text( // tulisan yang tampil di layar
            'Koneksi Server XAMPP', // teks yang dikirim atau ditampilkan
            style: TaniSewaTextStyles.titleLg, // atur bentuk, ukuran, dan warna tulisan
          ),
          content: Column( // susun ke bawah (atas ke bawah)
            mainAxisSize: MainAxisSize.min, // isi nilai untuk mainAxisSize
            crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
            children: [ // isi komponen di dalamnya
              Text( // tulisan yang tampil di layar
                'URL API Apache XAMPP (gunakan localhost untuk Web/Windows, 10.0.2.2 untuk Android Emulator, atau IP Wi-Fi laptop untuk HP fisik):', // teks yang dikirim atau ditampilkan
                style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                  color: TaniSewaColors.onSurfaceVariant, // atur warna
                  fontWeight: FontWeight.w500, // isi nilai untuk fontWeight
                ),
              ),
              const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
              TextField( // kotak ketik isian user
                controller: urlCtrl, // sambungkan kotak ketik ke penampung teks
                style: TaniSewaTextStyles.monoMd, // atur bentuk, ukuran, dan warna tulisan
                decoration: const InputDecoration( // atur hiasan dan garis pinggir kotak
                  hintText: 'http://localhost/tanisewa_api', // isi nilai untuk hintText
                ),
              ),
              const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
              if (statusInfo != null) // cek kalau datanya sudah ada
                Container( // kotak pembungkus tampilan
                  width: double.infinity, // atur ukuran lebar atau tinggi
                  padding: const EdgeInsets.all(TaniSewaSpacing.gutterSm), // atur jarak di dalam kotak
                  decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                    color: statusOk == true // atur warna
                        ? TaniSewaColors.successContainer // jalankan perintah ini
                        : TaniSewaColors.errorContainer, // isi nilai untuk 
                    borderRadius: BorderRadius.circular(TaniSewaRadius.sm), // bikin sudut kotak agak melengkung
                  ),
                  child: Text( // tulisan yang tampil di layar
                    statusInfo!, // jalankan perintah ini
                    style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                      color: statusOk == true // atur warna
                          ? TaniSewaColors.onSuccessContainer // jalankan perintah ini
                          : TaniSewaColors.onErrorContainer, // isi nilai untuk 
                    ),
                  ),
                ),
            ],
          ),
          actions: [ // isi nilai untuk actions
            TextButton( // jalankan perintah ini
              onPressed: testing // aksi saat tombol ditekan atau diubah
                  ? null // jalankan perintah ini
                  : () async { // isi nilai untuk 
                      setDialogState(() { // jalankan perintah ini
                        testing = true; // jalankan perintah ini
                        statusInfo = null; // jalankan perintah ini
                      });
                      await state.updateServerBaseUrl(urlCtrl.text); // tunggu sampai prosesnya selesai
                      try { // coba jalankan proses berikut
                        final res = await state.testServerConnection(); // siapkan variabel res
                        final tables = // siapkan variabel tables
                            (res['tables'] as List<dynamic>? ?? []).length; // jalankan perintah ini
                        setDialogState(() { // jalankan perintah ini
                          testing = false; // jalankan perintah ini
                          statusOk = true; // jalankan perintah ini
                          statusInfo = // jalankan perintah ini
                              'Terhubung ke MySQL "${res['database']}" ($tables tabel aktif).'; // teks yang dikirim atau ditampilkan
                        });
                      } catch (e) { // tangkap pesan gagalnya kalau error
                        setDialogState(() { // jalankan perintah ini
                          testing = false; // jalankan perintah ini
                          statusOk = false; // jalankan perintah ini
                          statusInfo = e.toString(); // jalankan perintah ini
                        });
                      }
                    },
              child: Text(testing ? 'Menguji...' : 'Tes Koneksi'), // tulisan yang tampil di layar
            ),
            FilledButton( // jalankan perintah ini
              style: FilledButton.styleFrom( // atur bentuk, ukuran, dan warna tulisan
                backgroundColor: TaniSewaColors.primary, // isi nilai untuk backgroundColor
              ),
              onPressed: () async { // aksi saat tombol ditekan atau diubah
                await state.updateServerBaseUrl(urlCtrl.text); // tunggu sampai prosesnya selesai
                try { // coba jalankan proses berikut
                  await state.refreshKatalog(); // tunggu sampai prosesnya selesai
                } catch (_) {} // tangkap pesan gagalnya kalau error
                if (ctx.mounted) Navigator.pop(ctx); // cek kondisi sebelum lanjut
              },
              child: const Text('Simpan'), // tulisan yang tampil di layar
            ),
          ],
        ),
      ),
    );
  }

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang

    return TaniSewaMobileShell( // tampilkan kerangka layar utama aplikasi
      header: Container( // kotak pembungkus tampilan
        padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
          horizontal: TaniSewaSpacing.pageMargin, // isi nilai untuk horizontal
          vertical: TaniSewaSpacing.gutterSm, // isi nilai untuk vertical
        ),
        alignment: Alignment.centerRight, // isi nilai untuk alignment
        child: TextButton.icon( // komponen tunggal di dalamnya
          onPressed: _openServerSettingsDialog, // aksi saat tombol ditekan atau diubah
          icon: Icon( // gambar ikon
            Icons.dns_outlined, // jalankan perintah ini
            size: 16, // isi nilai untuk size
            color: TaniSewaColors.primary, // atur warna
          ),
          label: Text( // tulisan yang tampil di layar
            'Server XAMPP', // teks yang dikirim atau ditampilkan
            style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
              color: TaniSewaColors.primary, // atur warna
            ),
          ),
        ),
      ),
      centerVertically: true, // isi nilai untuk centerVertically
      body: Column( // susun ke bawah (atas ke bawah)
        mainAxisSize: MainAxisSize.min, // isi nilai untuk mainAxisSize
        children: [ // isi komponen di dalamnya
          const TaniSewaBrandLogo(), // siapkan variabel data
          const SizedBox(height: TaniSewaSpacing.gutterXl), // siapkan variabel data
          Container( // kotak pembungkus tampilan
            padding: const EdgeInsets.all(TaniSewaSpacing.gutterLg), // atur jarak di dalam kotak
            decoration: BoxDecoration( // pengaturan warna dan sudut kotak
              color: TaniSewaColors.surfaceContainerLowest, // atur warna
              borderRadius: BorderRadius.circular(TaniSewaRadius.lg), // bikin sudut kotak agak melengkung
              border: Border.all(color: TaniSewaColors.outlineVariant), // atur warna
            ),
            child: Column( // susun ke bawah (atas ke bawah)
              crossAxisAlignment: CrossAxisAlignment.stretch, // atur posisi rata kiri/tengah/kanan
              children: [ // isi komponen di dalamnya
                _AuthSegmentedSwitcher( // jalankan perintah ini
                  isLoginActive: true, // isi nilai untuk isLoginActive
                  onTapLogin: () {}, // isi nilai untuk onTapLogin
                  onTapRegister: () => Navigator.pushReplacementNamed( // pindah ke halaman baru dan tutup halaman ini
                    context, // jalankan perintah ini
                    TaniSewaRoutes.register, // jalankan perintah ini
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterLg), // siapkan variabel data
                if (_errorMsg != null) ...[ // cek kalau datanya sudah ada
                  Container( // kotak pembungkus tampilan
                    padding: const EdgeInsets.all(TaniSewaSpacing.gutterSm), // atur jarak di dalam kotak
                    decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                      color: TaniSewaColors.errorContainer, // atur warna
                      borderRadius: BorderRadius.circular(TaniSewaRadius.def), // bikin sudut kotak agak melengkung
                    ),
                    child: Row( // susun ke samping (kiri ke kanan)
                      children: [ // isi komponen di dalamnya
                        Icon( // gambar ikon
                          Icons.error_outline_rounded, // jalankan perintah ini
                          size: 18, // isi nilai untuk size
                          color: TaniSewaColors.onErrorContainer, // atur warna
                        ),
                        const SizedBox(width: 8), // siapkan variabel data
                        Expanded( // isi sisa ruang yang masih kosong
                          child: Text( // tulisan yang tampil di layar
                            _errorMsg!, // jalankan perintah ini
                            style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                              color: TaniSewaColors.onErrorContainer, // atur warna
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data
                ],
                _LabeledField( // jalankan perintah ini
                  label: 'Email', // tulisan pada tombol/label
                  labelStyle: TaniSewaTextStyles.labelLg, // isi nilai untuk labelStyle
                  child: TextField( // kotak ketik isian user
                    controller: _emailCtrl, // sambungkan kotak ketik ke penampung teks
                    keyboardType: TextInputType.emailAddress, // isi nilai untuk keyboardType
                    textInputAction: TextInputAction.next, // isi nilai untuk textInputAction
                    style: TaniSewaTextStyles.bodyMd, // atur bentuk, ukuran, dan warna tulisan
                    decoration: const InputDecoration( // atur hiasan dan garis pinggir kotak
                      hintText: 'nama@email.com', // isi nilai untuk hintText
                    ),
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data
                _LabeledField( // jalankan perintah ini
                  label: 'Password', // tulisan pada tombol/label
                  labelStyle: TaniSewaTextStyles.labelLg, // isi nilai untuk labelStyle
                  child: TextField( // kotak ketik isian user
                    controller: _passwordCtrl, // sambungkan kotak ketik ke penampung teks
                    obscureText: _obscure, // isi nilai untuk obscureText
                    onSubmitted: (_) => _submitLogin(), // isi nilai untuk onSubmitted
                    style: TaniSewaTextStyles.bodyMd, // atur bentuk, ukuran, dan warna tulisan
                    decoration: InputDecoration( // atur hiasan dan garis pinggir kotak
                      hintText: 'Masukkan password akun', // isi nilai untuk hintText
                      suffixIcon: IconButton( // isi nilai untuk suffixIcon
                        icon: Icon( // gambar ikon
                          _obscure // jalankan perintah ini
                              ? Icons.visibility_off_outlined // jalankan perintah ini
                              : Icons.visibility_outlined, // isi nilai untuk 
                          size: 18, // isi nilai untuk size
                          color: TaniSewaColors.onSurfaceVariant, // atur warna
                        ),
                        onPressed: () => // aksi saat tombol ditekan atau diubah
                            setState(() => _obscure = !_obscure), // perbarui tampilan layar dengan data baru
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                Row( // susun ke samping (kiri ke kanan)
                  children: [ // isi komponen di dalamnya
                    SizedBox( // kasih jarak spasi antar elemen
                      width: 24, // atur ukuran lebar atau tinggi
                      height: 24, // atur ukuran lebar atau tinggi
                      child: Checkbox( // komponen tunggal di dalamnya
                        value: _remember, // isi nilai untuk value
                        onChanged: (v) => // aksi saat tombol ditekan atau diubah
                            setState(() => _remember = v ?? true), // perbarui tampilan layar dengan data baru
                      ),
                    ),
                    const SizedBox(width: TaniSewaSpacing.gutterSm), // siapkan variabel data
                    GestureDetector( // jalankan perintah ini
                      onTap: () => setState(() => _remember = !_remember), // perbarui tampilan layar dengan data baru
                      child: Text( // tulisan yang tampil di layar
                        'Simpan sesi login', // teks yang dikirim atau ditampilkan
                        style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                          color: TaniSewaColors.onSurfaceVariant, // atur warna
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data
                TaniSewaPrimaryButton( // tombol utama warna coklat bata
                  label: 'Masuk sebagai Penyewa', // tulisan pada tombol/label
                  loading: state.isBusy, // isi nilai untuk loading
                  onTap: () => _submitLogin(expectedRole: 'penyewa'), // aksi saat tombol ditekan atau diubah
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                TaniSewaSecondaryButton( // tombol kedua dengan garis tepi
                  icon: Icons.admin_panel_settings_outlined, // ikon pendukung
                  label: 'Masuk sebagai Admin', // tulisan pada tombol/label
                  onTap: state.isBusy // aksi saat tombol ditekan atau diubah
                      ? null // jalankan perintah ini
                      : () => _submitLogin(expectedRole: 'admin'), // isi nilai untuk 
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
