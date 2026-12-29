part of 'auth_screens.dart'; // sambungkan ke file induknya

// ============================================================================
// Halaman Register: pendaftaran akun baru khusus role Penyewa.
// ============================================================================

class RegisterScreen extends StatefulWidget { // halaman RegisterScreen
  const RegisterScreen({super.key}); // siapkan variabel data

  @override // ubah fungsi bawaan
  State<RegisterScreen> createState() => _RegisterScreenState(); // jalankan perintah ini
}

class _RegisterScreenState extends State<RegisterScreen> { // pengatur tampilan untuk RegisterScreen
  final TextEditingController _nameCtrl = TextEditingController(); // siapkan variabel _nameCtrl
  final TextEditingController _emailCtrl = TextEditingController(); // siapkan variabel _emailCtrl
  final TextEditingController _phoneCtrl = TextEditingController(); // siapkan variabel _phoneCtrl
  final TextEditingController _addressCtrl = TextEditingController(); // siapkan variabel _addressCtrl
  final TextEditingController _passwordCtrl = TextEditingController(); // siapkan variabel _passwordCtrl
  bool _obscure = true; // jalankan perintah ini
  String? _errorMsg; // jalankan perintah ini

  @override // ubah fungsi bawaan
  void dispose() { // bersihkan memori pas halaman ditutup
    _nameCtrl.dispose(); // hapus controller supaya memori gak penuh
    _emailCtrl.dispose(); // hapus controller supaya memori gak penuh
    _phoneCtrl.dispose(); // hapus controller supaya memori gak penuh
    _addressCtrl.dispose(); // hapus controller supaya memori gak penuh
    _passwordCtrl.dispose(); // hapus controller supaya memori gak penuh
    super.dispose(); // jalankan pembersihan halaman
  }

  Future<void> _daftarPenyewa() async { // proses yang menunggu hasil dari server atau perangkat
    final nama = _nameCtrl.text.trim(); // siapkan variabel nama
    final email = _emailCtrl.text.trim(); // siapkan variabel email
    final hp = _phoneCtrl.text.trim(); // siapkan variabel hp
    final alamat = _addressCtrl.text.trim(); // siapkan variabel alamat
    final pass = _passwordCtrl.text; // siapkan variabel pass

    if (nama.isEmpty || email.isEmpty || hp.isEmpty || pass.isEmpty) { // cek kalau isiannya masih kosong
      setState(() => _errorMsg = 'Nama, email, nomor HP, dan password wajib diisi.'); // perbarui tampilan layar dengan data baru
      return; // jalankan perintah ini
    }
    if (pass.length < 6) { // cek kondisi sebelum lanjut
      setState(() => _errorMsg = 'Password minimal 6 karakter.'); // perbarui tampilan layar dengan data baru
      return; // jalankan perintah ini
    }

    setState(() => _errorMsg = null); // Bersihkan pesan error sebelumnya
    final state = TaniSewaScope.of(context); // Ambil state global aplikasi
    try { // coba jalankan proses berikut
      await state.registerPenyewa( // Daftarkan akun baru ke database dengan role penyewa
        name: nama, // isi nilai untuk name
        email: email, // isi nilai untuk email
        phone: hp, // isi nilai untuk phone
        password: pass, // isi nilai untuk password
        address: alamat, // isi nilai untuk address
      );
      if (!mounted) return; // pastikan halaman masih terbuka sebelum lanjut
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.katalog); // pindah ke halaman baru dan tutup halaman ini
    } on ApiException catch (e) { // tangkap pesan gagalnya kalau error
      if (!mounted) return; // pastikan halaman masih terbuka sebelum lanjut
      setState(() => _errorMsg = e.message); // perbarui tampilan layar dengan data baru
    } catch (e) { // tangkap pesan gagalnya kalau error
      if (!mounted) return; // pastikan halaman masih terbuka sebelum lanjut
      setState(() => _errorMsg = e.toString()); // perbarui tampilan layar dengan data baru
    }
  }

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang

    return TaniSewaMobileShell( // tampilkan kerangka layar utama aplikasi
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
                  isLoginActive: false, // isi nilai untuk isLoginActive
                  onTapLogin: () => Navigator.pushReplacementNamed( // pindah ke halaman baru dan tutup halaman ini
                    context, // jalankan perintah ini
                    TaniSewaRoutes.login, // jalankan perintah ini
                  ),
                  onTapRegister: () {}, // isi nilai untuk onTapRegister
                ),
                const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data
                if (_errorMsg != null) ...[ // cek kalau datanya sudah ada
                  Container( // kotak pembungkus tampilan
                    padding: const EdgeInsets.all(TaniSewaSpacing.gutterSm), // atur jarak di dalam kotak
                    decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                      color: TaniSewaColors.errorContainer, // atur warna
                      borderRadius: BorderRadius.circular(TaniSewaRadius.def), // bikin sudut kotak agak melengkung
                    ),
                    child: Text( // tulisan yang tampil di layar
                      _errorMsg!, // jalankan perintah ini
                      style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                        color: TaniSewaColors.onErrorContainer, // atur warna
                      ),
                    ),
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                ],
                _LabeledField( // jalankan perintah ini
                  label: 'Nama Lengkap', // tulisan pada tombol/label
                  labelStyle: TaniSewaTextStyles.labelSm, // isi nilai untuk labelStyle
                  child: TextField( // kotak ketik isian user
                    controller: _nameCtrl, // sambungkan kotak ketik ke penampung teks
                    style: TaniSewaTextStyles.bodyMd, // atur bentuk, ukuran, dan warna tulisan
                    decoration: const InputDecoration( // atur hiasan dan garis pinggir kotak
                      hintText: 'Masukkan nama lengkap', // isi nilai untuk hintText
                    ),
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                _LabeledField( // jalankan perintah ini
                  label: 'Email', // tulisan pada tombol/label
                  labelStyle: TaniSewaTextStyles.labelSm, // isi nilai untuk labelStyle
                  child: TextField( // kotak ketik isian user
                    controller: _emailCtrl, // sambungkan kotak ketik ke penampung teks
                    keyboardType: TextInputType.emailAddress, // isi nilai untuk keyboardType
                    style: TaniSewaTextStyles.bodyMd, // atur bentuk, ukuran, dan warna tulisan
                    decoration: const InputDecoration( // atur hiasan dan garis pinggir kotak
                      hintText: 'nama@email.com', // isi nilai untuk hintText
                    ),
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                _LabeledField( // jalankan perintah ini
                  label: 'Nomor HP', // tulisan pada tombol/label
                  labelStyle: TaniSewaTextStyles.labelSm, // isi nilai untuk labelStyle
                  child: TextField( // kotak ketik isian user
                    controller: _phoneCtrl, // sambungkan kotak ketik ke penampung teks
                    keyboardType: TextInputType.phone, // isi nilai untuk keyboardType
                    style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                      fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                    ),
                    decoration: const InputDecoration( // atur hiasan dan garis pinggir kotak
                      hintText: '08xxxxxxxxxx', // isi nilai untuk hintText
                    ),
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                _LabeledField( // jalankan perintah ini
                  label: 'Alamat Lahan / Domisili', // tulisan pada tombol/label
                  labelStyle: TaniSewaTextStyles.labelSm, // isi nilai untuk labelStyle
                  child: TextField( // kotak ketik isian user
                    controller: _addressCtrl, // sambungkan kotak ketik ke penampung teks
                    style: TaniSewaTextStyles.bodyMd, // atur bentuk, ukuran, dan warna tulisan
                    decoration: const InputDecoration( // atur hiasan dan garis pinggir kotak
                      hintText: 'Desa / Dusun / Kecamatan', // isi nilai untuk hintText
                    ),
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                _LabeledField( // jalankan perintah ini
                  label: 'Password (min. 6 karakter)', // tulisan pada tombol/label
                  labelStyle: TaniSewaTextStyles.labelSm, // isi nilai untuk labelStyle
                  child: TextField( // kotak ketik isian user
                    controller: _passwordCtrl, // sambungkan kotak ketik ke penampung teks
                    obscureText: _obscure, // isi nilai untuk obscureText
                    style: TaniSewaTextStyles.bodyMd, // atur bentuk, ukuran, dan warna tulisan
                    decoration: InputDecoration( // atur hiasan dan garis pinggir kotak
                      hintText: 'Buat password', // isi nilai untuk hintText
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
                const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data
                TaniSewaPrimaryButton( // tombol utama warna coklat bata
                  label: 'Daftar Akun Penyewa', // tulisan pada tombol/label
                  loading: state.isBusy, // isi nilai untuk loading
                  onTap: _daftarPenyewa, // aksi saat tombol ditekan atau diubah
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

