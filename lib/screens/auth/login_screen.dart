part of 'auth_screens.dart';

// ============================================================================
// Halaman Login: masuk sebagai Penyewa atau Admin serta setting URL server.
// ============================================================================

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  bool _remember = true;
  bool _obscure = true;
  String? _errorMsg;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  /// Memvalidasi input form login lalu mengirim email & password ke server.
  Future<void> _submitLogin({String? expectedRole}) async {
    final email = _emailCtrl.text.trim(); // Ambil email dan hapus spasi berlebih
    final password = _passwordCtrl.text; // Ambil password yang diketik user
    if (email.isEmpty || password.isEmpty) {
      setState(() => _errorMsg = 'Email dan password wajib diisi.'); // Tampilkan pesan error jika kosong
      return;
    }

    setState(() => _errorMsg = null); // Reset pesan error sebelum request ke server
    final state = TaniSewaScope.of(context); // Ambil state global aplikasi
    try {
      final user = await state.login( // Kirim kredensial login ke API (XAMPP / Supabase)
        email: email,
        password: password,
        expectedRole: expectedRole, // Pastikan role akun sesuai tombol (Penyewa / Admin)
        remember: _remember, // Simpan sesi agar tetap login saat aplikasi dibuka lagi
      );
      if (!mounted) return;
      Navigator.pushReplacementNamed( // Arahkan ke halaman utama sesuai role user
        context,
        user.role == UserRole.admin
            ? TaniSewaRoutes.admin
            : TaniSewaRoutes.katalog,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMsg = e.message); // Tampilkan pesan gagal dari server
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMsg = e.toString());
    }
  }

  Future<void> _openServerSettingsDialog() async {
    final state = TaniSewaScope.of(context);
    final urlCtrl = TextEditingController(text: state.apiBaseUrl);
    String? statusInfo;
    bool? statusOk;
    bool testing = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: TaniSewaColors.surfaceContainerLowest,
          title: Text(
            'Koneksi Server XAMPP',
            style: TaniSewaTextStyles.titleLg,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'URL API Apache XAMPP (gunakan localhost untuk Web/Windows, 10.0.2.2 untuk Android Emulator, atau IP Wi-Fi laptop untuk HP fisik):',
                style: TaniSewaTextStyles.labelSm.copyWith(
                  color: TaniSewaColors.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: TaniSewaSpacing.gutterSm),
              TextField(
                controller: urlCtrl,
                style: TaniSewaTextStyles.monoMd,
                decoration: const InputDecoration(
                  hintText: 'http://localhost/tanisewa_api',
                ),
              ),
              const SizedBox(height: TaniSewaSpacing.gutterSm),
              if (statusInfo != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(TaniSewaSpacing.gutterSm),
                  decoration: BoxDecoration(
                    color: statusOk == true
                        ? TaniSewaColors.successContainer
                        : TaniSewaColors.errorContainer,
                    borderRadius: BorderRadius.circular(TaniSewaRadius.sm),
                  ),
                  child: Text(
                    statusInfo!,
                    style: TaniSewaTextStyles.labelSm.copyWith(
                      color: statusOk == true
                          ? TaniSewaColors.onSuccessContainer
                          : TaniSewaColors.onErrorContainer,
                    ),
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: testing
                  ? null
                  : () async {
                      setDialogState(() {
                        testing = true;
                        statusInfo = null;
                      });
                      await state.updateServerBaseUrl(urlCtrl.text);
                      try {
                        final res = await state.testServerConnection();
                        final tables =
                            (res['tables'] as List<dynamic>? ?? []).length;
                        setDialogState(() {
                          testing = false;
                          statusOk = true;
                          statusInfo =
                              'Terhubung ke MySQL "${res['database']}" ($tables tabel aktif).';
                        });
                      } catch (e) {
                        setDialogState(() {
                          testing = false;
                          statusOk = false;
                          statusInfo = e.toString();
                        });
                      }
                    },
              child: Text(testing ? 'Menguji...' : 'Tes Koneksi'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: TaniSewaColors.primary,
              ),
              onPressed: () async {
                await state.updateServerBaseUrl(urlCtrl.text);
                try {
                  await state.refreshKatalog();
                } catch (_) {}
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = TaniSewaScope.of(context);

    return TaniSewaMobileShell(
      header: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: TaniSewaSpacing.pageMargin,
          vertical: TaniSewaSpacing.gutterSm,
        ),
        alignment: Alignment.centerRight,
        child: TextButton.icon(
          onPressed: _openServerSettingsDialog,
          icon: Icon(
            Icons.dns_outlined,
            size: 16,
            color: TaniSewaColors.primary,
          ),
          label: Text(
            'Server XAMPP',
            style: TaniSewaTextStyles.labelSm.copyWith(
              color: TaniSewaColors.primary,
            ),
          ),
        ),
      ),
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
                  isLoginActive: true,
                  onTapLogin: () {},
                  onTapRegister: () => Navigator.pushReplacementNamed(
                    context,
                    TaniSewaRoutes.register,
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterLg),
                if (_errorMsg != null) ...[
                  Container(
                    padding: const EdgeInsets.all(TaniSewaSpacing.gutterSm),
                    decoration: BoxDecoration(
                      color: TaniSewaColors.errorContainer,
                      borderRadius: BorderRadius.circular(TaniSewaRadius.def),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          size: 18,
                          color: TaniSewaColors.onErrorContainer,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMsg!,
                            style: TaniSewaTextStyles.labelSm.copyWith(
                              color: TaniSewaColors.onErrorContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterMd),
                ],
                _LabeledField(
                  label: 'Email',
                  labelStyle: TaniSewaTextStyles.labelLg,
                  child: TextField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    style: TaniSewaTextStyles.bodyMd,
                    decoration: const InputDecoration(
                      hintText: 'nama@email.com',
                    ),
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterMd),
                _LabeledField(
                  label: 'Password',
                  labelStyle: TaniSewaTextStyles.labelLg,
                  child: TextField(
                    controller: _passwordCtrl,
                    obscureText: _obscure,
                    onSubmitted: (_) => _submitLogin(),
                    style: TaniSewaTextStyles.bodyMd,
                    decoration: InputDecoration(
                      hintText: 'Masukkan password akun',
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
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                Row(
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: Checkbox(
                        value: _remember,
                        onChanged: (v) =>
                            setState(() => _remember = v ?? true),
                      ),
                    ),
                    const SizedBox(width: TaniSewaSpacing.gutterSm),
                    GestureDetector(
                      onTap: () => setState(() => _remember = !_remember),
                      child: Text(
                        'Simpan sesi login',
                        style: TaniSewaTextStyles.bodyMd.copyWith(
                          color: TaniSewaColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: TaniSewaSpacing.gutterMd),
                TaniSewaPrimaryButton(
                  label: 'Masuk sebagai Penyewa',
                  loading: state.isBusy,
                  onTap: () => _submitLogin(expectedRole: 'penyewa'),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                TaniSewaSecondaryButton(
                  icon: Icons.admin_panel_settings_outlined,
                  label: 'Masuk sebagai Admin',
                  onTap: state.isBusy
                      ? null
                      : () => _submitLogin(expectedRole: 'admin'),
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
