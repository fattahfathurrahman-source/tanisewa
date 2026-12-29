part of 'auth_screens.dart';

// ============================================================================
// Halaman Register: pendaftaran akun baru khusus role Penyewa.
// ============================================================================

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _addressCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  bool _obscure = true;
  String? _errorMsg;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _daftarPenyewa() async {
    final nama = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final hp = _phoneCtrl.text.trim();
    final alamat = _addressCtrl.text.trim();
    final pass = _passwordCtrl.text;

    if (nama.isEmpty || email.isEmpty || hp.isEmpty || pass.isEmpty) {
      setState(() => _errorMsg = 'Nama, email, nomor HP, dan password wajib diisi.');
      return;
    }
    if (pass.length < 6) {
      setState(() => _errorMsg = 'Password minimal 6 karakter.');
      return;
    }

    setState(() => _errorMsg = null); // Bersihkan pesan error sebelumnya
    final state = TaniSewaScope.of(context); // Ambil state global aplikasi
    try {
      await state.registerPenyewa( // Daftarkan akun baru ke database dengan role penyewa
        name: nama,
        email: email,
        phone: hp,
        password: pass,
        address: alamat,
      );
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.katalog);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMsg = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMsg = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = TaniSewaScope.of(context);

    return TaniSewaMobileShell(
      centerVertically: true,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const TaniSewaBrandLogo(),
          const SizedBox(height: TaniSewaSpacing.gutterXl),
          Container(
            padding: const EdgeInsets.all(TaniSewaSpacing.gutterLg),
            decoration: BoxDecoration(
              color: TaniSewaColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(TaniSewaRadius.lg),
              border: Border.all(color: TaniSewaColors.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _AuthSegmentedSwitcher(
                  isLoginActive: false,
                  onTapLogin: () => Navigator.pushReplacementNamed(
                    context,
                    TaniSewaRoutes.login,
                  ),
                  onTapRegister: () {},
                ),
                const SizedBox(height: TaniSewaSpacing.gutterMd),
                if (_errorMsg != null) ...[
                  Container(
                    padding: const EdgeInsets.all(TaniSewaSpacing.gutterSm),
                    decoration: BoxDecoration(
                      color: TaniSewaColors.errorContainer,
                      borderRadius: BorderRadius.circular(TaniSewaRadius.def),
                    ),
                    child: Text(
                      _errorMsg!,
                      style: TaniSewaTextStyles.labelSm.copyWith(
                        color: TaniSewaColors.onErrorContainer,
                      ),
                    ),
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm),
                ],
                _LabeledField(
                  label: 'Nama Lengkap',
                  labelStyle: TaniSewaTextStyles.labelSm,
                  child: TextField(
                    controller: _nameCtrl,
                    style: TaniSewaTextStyles.bodyMd,
                    decoration: const InputDecoration(
                      hintText: 'Masukkan nama lengkap',
                    ),
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                _LabeledField(
                  label: 'Email',
                  labelStyle: TaniSewaTextStyles.labelSm,
                  child: TextField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    style: TaniSewaTextStyles.bodyMd,
                    decoration: const InputDecoration(
                      hintText: 'nama@email.com',
                    ),
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                _LabeledField(
                  label: 'Nomor HP',
                  labelStyle: TaniSewaTextStyles.labelSm,
                  child: TextField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    style: TaniSewaTextStyles.bodyMd.copyWith(
                      fontFeatures: TaniSewaTextStyles.tabular,
                    ),
                    decoration: const InputDecoration(
                      hintText: '08xxxxxxxxxx',
                    ),
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                _LabeledField(
                  label: 'Alamat Lahan / Domisili',
                  labelStyle: TaniSewaTextStyles.labelSm,
                  child: TextField(
                    controller: _addressCtrl,
                    style: TaniSewaTextStyles.bodyMd,
                    decoration: const InputDecoration(
                      hintText: 'Desa / Dusun / Kecamatan',
                    ),
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                _LabeledField(
                  label: 'Password (min. 6 karakter)',
                  labelStyle: TaniSewaTextStyles.labelSm,
                  child: TextField(
                    controller: _passwordCtrl,
                    obscureText: _obscure,
                    style: TaniSewaTextStyles.bodyMd,
                    decoration: InputDecoration(
                      hintText: 'Buat password',
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 18,
                          color: TaniSewaColors.onSurfaceVariant,
                        ),
                        onPressed: () =>
                            setState(() => _obscure = !_obscure),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterMd),
                TaniSewaPrimaryButton(
                  label: 'Daftar Akun Penyewa',
                  loading: state.isBusy,
                  onTap: _daftarPenyewa,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

