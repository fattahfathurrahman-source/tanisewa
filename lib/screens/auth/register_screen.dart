part of 'auth_screens.dart'; // Bagian dari file induknya agar bisa berbagi helper & import

// ============================================================================
// Halaman Register: pendaftaran akun baru khusus role Penyewa.
// ============================================================================

class RegisterScreen extends StatefulWidget { // Definisi class RegisterScreen
  const RegisterScreen({super.key}); // Inisialisasi nilai variabel

  @override // Menimpa (override) method bawaan class induk
  State<RegisterScreen> createState() => _RegisterScreenState(); // Eksekusi pernyataan/properti program
}

class _RegisterScreenState extends State<RegisterScreen> { // Definisi class _RegisterScreenState
  final TextEditingController _nameCtrl = TextEditingController(); // Inisialisasi nilai _nameCtrl
  final TextEditingController _emailCtrl = TextEditingController(); // Inisialisasi nilai _emailCtrl
  final TextEditingController _phoneCtrl = TextEditingController(); // Inisialisasi nilai _phoneCtrl
  final TextEditingController _addressCtrl = TextEditingController(); // Inisialisasi nilai _addressCtrl
  final TextEditingController _passwordCtrl = TextEditingController(); // Inisialisasi nilai _passwordCtrl
  bool _obscure = true; // Eksekusi pernyataan/properti program
  String? _errorMsg; // Eksekusi pernyataan/properti program

  @override // Menimpa (override) method bawaan class induk
  void dispose() { // Membersihkan controller/timer saat halaman ditutup
    _nameCtrl.dispose(); // Bebaskan memori controller/timer
    _emailCtrl.dispose(); // Bebaskan memori controller/timer
    _phoneCtrl.dispose(); // Bebaskan memori controller/timer
    _addressCtrl.dispose(); // Bebaskan memori controller/timer
    _passwordCtrl.dispose(); // Bebaskan memori controller/timer
    super.dispose(); // Jalankan pembersihan bawaan State
  }

  Future<void> _daftarPenyewa() async { // Fungsi asynchronous yang mengembalikan Future
    final nama = _nameCtrl.text.trim(); // Inisialisasi nilai nama
    final email = _emailCtrl.text.trim(); // Inisialisasi nilai email
    final hp = _phoneCtrl.text.trim(); // Inisialisasi nilai hp
    final alamat = _addressCtrl.text.trim(); // Inisialisasi nilai alamat
    final pass = _passwordCtrl.text; // Inisialisasi nilai pass

    if (nama.isEmpty || email.isEmpty || hp.isEmpty || pass.isEmpty) { // Pengecekan kondisi percabangan
      setState(() => _errorMsg = 'Nama, email, nomor HP, dan password wajib diisi.'); // Perbarui state lokal dan gambar ulang tampilan layar
      return; // Eksekusi pernyataan/properti program
    }
    if (pass.length < 6) { // Pengecekan kondisi percabangan
      setState(() => _errorMsg = 'Password minimal 6 karakter.'); // Perbarui state lokal dan gambar ulang tampilan layar
      return; // Eksekusi pernyataan/properti program
    }

    setState(() => _errorMsg = null); // Bersihkan pesan error sebelumnya
    final state = TaniSewaScope.of(context); // Ambil state global aplikasi
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      await state.registerPenyewa( // Daftarkan akun baru ke database dengan role penyewa
        name: nama, // Eksekusi pernyataan/properti program
        email: email, // Eksekusi pernyataan/properti program
        phone: hp, // Eksekusi pernyataan/properti program
        password: pass, // Eksekusi pernyataan/properti program
        address: alamat, // Eksekusi pernyataan/properti program
      );
      if (!mounted) return; // Pengecekan kondisi percabangan
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.katalog); // Pindah halaman dan ganti halaman saat ini dari riwayat
    } on ApiException catch (e) { // Tangani error jika proses di dalam try gagal
      if (!mounted) return; // Pengecekan kondisi percabangan
      setState(() => _errorMsg = e.message); // Perbarui state lokal dan gambar ulang tampilan layar
    } catch (e) { // Tangani error jika proses di dalam try gagal
      if (!mounted) return; // Pengecekan kondisi percabangan
      setState(() => _errorMsg = e.toString()); // Perbarui state lokal dan gambar ulang tampilan layar
    }
  }

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState

    return TaniSewaMobileShell( // Kembalikan kerangka tata letak utama aplikasi mobile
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
                  isLoginActive: false, // Eksekusi pernyataan/properti program
                  onTapLogin: () => Navigator.pushReplacementNamed( // Pindah halaman dan ganti halaman saat ini dari riwayat
                    context, // Eksekusi pernyataan/properti program
                    TaniSewaRoutes.login, // Eksekusi pernyataan/properti program
                  ),
                  onTapRegister: () {}, // Eksekusi pernyataan/properti program
                ),
                const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel
                if (_errorMsg != null) ...[ // Pengecekan kondisi percabangan
                  Container( // Wadah pembungkus dengan padding, warna latar, atau border
                    padding: const EdgeInsets.all(TaniSewaSpacing.gutterSm), // Pengaturan jarak isi di dalam elemen
                    decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                      color: TaniSewaColors.errorContainer, // Pengaturan warna elemen
                      borderRadius: BorderRadius.circular(TaniSewaRadius.def), // Pembulatan sudut kotak
                    ),
                    child: Text( // Tampilkan widget teks di layar
                      _errorMsg!, // Eksekusi pernyataan/properti program
                      style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                        color: TaniSewaColors.onErrorContainer, // Pengaturan warna elemen
                      ),
                    ),
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                ],
                _LabeledField( // Eksekusi pernyataan/properti program
                  label: 'Nama Lengkap', // Teks label yang ditampilkan pada komponen
                  labelStyle: TaniSewaTextStyles.labelSm, // Eksekusi pernyataan/properti program
                  child: TextField( // Kolom input teks yang dapat diketik pengguna
                    controller: _nameCtrl, // Hubungkan input dengan controller teks
                    style: TaniSewaTextStyles.bodyMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                    decoration: const InputDecoration( // Pengaturan tampilan dekorasi/border
                      hintText: 'Masukkan nama lengkap', // Eksekusi pernyataan/properti program
                    ),
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                _LabeledField( // Eksekusi pernyataan/properti program
                  label: 'Email', // Teks label yang ditampilkan pada komponen
                  labelStyle: TaniSewaTextStyles.labelSm, // Eksekusi pernyataan/properti program
                  child: TextField( // Kolom input teks yang dapat diketik pengguna
                    controller: _emailCtrl, // Hubungkan input dengan controller teks
                    keyboardType: TextInputType.emailAddress, // Eksekusi pernyataan/properti program
                    style: TaniSewaTextStyles.bodyMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                    decoration: const InputDecoration( // Pengaturan tampilan dekorasi/border
                      hintText: 'nama@email.com', // Eksekusi pernyataan/properti program
                    ),
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                _LabeledField( // Eksekusi pernyataan/properti program
                  label: 'Nomor HP', // Teks label yang ditampilkan pada komponen
                  labelStyle: TaniSewaTextStyles.labelSm, // Eksekusi pernyataan/properti program
                  child: TextField( // Kolom input teks yang dapat diketik pengguna
                    controller: _phoneCtrl, // Hubungkan input dengan controller teks
                    keyboardType: TextInputType.phone, // Eksekusi pernyataan/properti program
                    style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                      fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                    ),
                    decoration: const InputDecoration( // Pengaturan tampilan dekorasi/border
                      hintText: '08xxxxxxxxxx', // Eksekusi pernyataan/properti program
                    ),
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                _LabeledField( // Eksekusi pernyataan/properti program
                  label: 'Alamat Lahan / Domisili', // Teks label yang ditampilkan pada komponen
                  labelStyle: TaniSewaTextStyles.labelSm, // Eksekusi pernyataan/properti program
                  child: TextField( // Kolom input teks yang dapat diketik pengguna
                    controller: _addressCtrl, // Hubungkan input dengan controller teks
                    style: TaniSewaTextStyles.bodyMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                    decoration: const InputDecoration( // Pengaturan tampilan dekorasi/border
                      hintText: 'Desa / Dusun / Kecamatan', // Eksekusi pernyataan/properti program
                    ),
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                _LabeledField( // Eksekusi pernyataan/properti program
                  label: 'Password (min. 6 karakter)', // Teks label yang ditampilkan pada komponen
                  labelStyle: TaniSewaTextStyles.labelSm, // Eksekusi pernyataan/properti program
                  child: TextField( // Kolom input teks yang dapat diketik pengguna
                    controller: _passwordCtrl, // Hubungkan input dengan controller teks
                    obscureText: _obscure, // Eksekusi pernyataan/properti program
                    style: TaniSewaTextStyles.bodyMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                    decoration: InputDecoration( // Pengaturan tampilan dekorasi/border
                      hintText: 'Buat password', // Eksekusi pernyataan/properti program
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
                const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel
                TaniSewaPrimaryButton( // Tombol aksi utama berwarna primer TaniSewa
                  label: 'Daftar Akun Penyewa', // Teks label yang ditampilkan pada komponen
                  loading: state.isBusy, // Eksekusi pernyataan/properti program
                  onTap: _daftarPenyewa, // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

