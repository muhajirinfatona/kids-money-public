import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'application/app_state.dart';
import 'core/config/supabase_config.dart';
import 'domain/models/kids_money_models.dart';
import 'presentation/kids_money_home.dart';
import 'presentation/html_kids_money_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SupabaseConfig.validate();
  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      anonKey: SupabaseConfig.publishableKey,
    );
  }
  runApp(KidsMoneyApp(
    state: AppState(
      client: SupabaseConfig.isConfigured ? Supabase.instance.client : null,
    ),
  ));
}

class KidsMoneyApp extends StatelessWidget {
  const KidsMoneyApp({required this.state, super.key});
  final AppState state;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Money Kids',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: MoneyUiColors.cream50,
          colorScheme: ColorScheme.fromSeed(
            seedColor: MoneyUiColors.forest700,
          ).copyWith(
            primary: MoneyUiColors.forest700,
            secondary: MoneyUiColors.honey500,
            surface: MoneyUiColors.cream50,
            error: MoneyUiColors.coral600,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: MoneyUiColors.cream50,
            foregroundColor: MoneyUiColors.forest900,
            elevation: 0,
            scrolledUnderElevation: 0,
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: MoneyUiColors.cream50,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: MoneyUiColors.cream200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: MoneyUiColors.cream200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide:
                  const BorderSide(color: MoneyUiColors.forest700, width: 1.6),
            ),
          ),
          navigationBarTheme: NavigationBarThemeData(
            height: 72,
            backgroundColor: Colors.white,
            elevation: 8,
            shadowColor: MoneyUiColors.forest900.withOpacity(.08),
            indicatorColor: MoneyUiColors.forest100,
            labelTextStyle: MaterialStateProperty.resolveWith((states) {
              final selected = states.contains(MaterialState.selected);
              return TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected
                    ? MoneyUiColors.forest700
                    : MoneyUiColors.forest900.withOpacity(.48),
              );
            }),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: MoneyUiColors.forest700,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              textStyle: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
        home: _KidsMoneyEntry(state: state),
      );
}

class _KidsMoneyEntry extends StatelessWidget {
  const _KidsMoneyEntry({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: state,
        builder: (context, _) {
          if (!state.onboardingLoaded) return const _BrandSplash();
          if (!state.onboardingCompleted) {
            return _WelcomeOnboarding(
              onFinish: () async {
                try {
                  await state.completeOnboarding();
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Onboarding selesai. Kamu dapat lanjut.'),
                      ),
                    );
                    state.onboardingCompleted = true;
                    state.notifyListeners();
                  }
                }
              },
            );
          }
          if (state.isConfigured && !state.isSignedIn) {
            return LoginPage(state: state);
          }
          return HomePage(state: state);
        },
      );
}

class _BrandSplash extends StatelessWidget {
  const _BrandSplash();

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: MoneyUiColors.forest700,
        body: Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              width: 112,
              height: 112,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(.12),
                borderRadius: BorderRadius.circular(32),
              ),
              child: Image.asset('assets/branding/kids_money_logo.png'),
            ),
            const SizedBox(height: 20),
            const Text('Kids Money',
                style: TextStyle(
                    color: MoneyUiColors.cream50,
                    fontSize: 29,
                    fontWeight: FontWeight.w900)),
            const SizedBox(height: 7),
            const Text('Belajar mengelola uang bersama keluarga',
                textAlign: TextAlign.center,
                style: TextStyle(color: MoneyUiColors.forest100, fontSize: 13)),
            const SizedBox(height: 26),
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: MoneyUiColors.honey500,
              ),
            ),
          ]),
        ),
      );
}

class _WelcomeOnboarding extends StatefulWidget {
  const _WelcomeOnboarding({required this.onFinish});
  final Future<void> Function() onFinish;

  @override
  State<_WelcomeOnboarding> createState() => _WelcomeOnboardingState();
}

class _WelcomeOnboardingState extends State<_WelcomeOnboarding> {
  final _controller = PageController();
  int _index = 0;
  bool _finishing = false;

  static const _slides = <_WelcomeSlideData>[
    _WelcomeSlideData(
      icon: Icons.account_balance_wallet_rounded,
      color: MoneyUiColors.forest100,
      iconColor: MoneyUiColors.forest700,
      title: 'Belajar dari uang saku',
      description:
          'Catat uang masuk dan keluar. Bagi saldo ke dompet Jajan, Tabungan, dan Berbagi.',
    ),
    _WelcomeSlideData(
      icon: Icons.flag_rounded,
      color: MoneyUiColors.honey100,
      iconColor: MoneyUiColors.honey700,
      title: 'Menabung dengan tujuan',
      description:
          'Buat target impian bersama anak dan lihat perkembangannya dari waktu ke waktu.',
    ),
    _WelcomeSlideData(
      icon: Icons.task_alt_rounded,
      color: MoneyUiColors.coral100,
      iconColor: MoneyUiColors.coral600,
      title: 'Misi bersama orang tua',
      description:
          'Anak dapat mengajukan misi selesai. Orang tua tetap memegang kendali persetujuan.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (_finishing) return;
    setState(() => _finishing = true);
    await widget.onFinish();
  }

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_index];
    final last = _index == _slides.length - 1;
    return Scaffold(
      backgroundColor: MoneyUiColors.cream50,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 22),
          child: Column(children: [
            Row(children: [
              Image.asset('assets/branding/kids_money_logo.png', width: 38, height: 38),
              const SizedBox(width: 9),
              const Text('Kids Money',
                  style: TextStyle(
                      color: MoneyUiColors.forest900,
                      fontWeight: FontWeight.w900,
                      fontSize: 16)),
              const Spacer(),
              TextButton(
                onPressed: _finishing ? null : _finish,
                child: const Text('Lewati'),
              ),
            ]),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (value) => setState(() => _index = value),
                itemBuilder: (context, index) {
                  final item = _slides[index];
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 148,
                        height: 148,
                        decoration: BoxDecoration(
                          color: item.color,
                          borderRadius: BorderRadius.circular(42),
                        ),
                        child: Icon(item.icon, size: 72, color: item.iconColor),
                      ),
                      const SizedBox(height: 34),
                      Text(item.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: MoneyUiColors.forest900,
                              fontSize: 25,
                              fontWeight: FontWeight.w900)),
                      const SizedBox(height: 12),
                      Text(item.description,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: MoneyUiColors.muted,
                              fontSize: 14,
                              height: 1.55)),
                    ],
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_slides.length, (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: index == _index ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: index == _index
                          ? MoneyUiColors.forest700
                          : MoneyUiColors.cream200,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  )),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: _finishing
                    ? null
                    : last
                        ? _finish
                        : () => _controller.nextPage(
                              duration: const Duration(milliseconds: 260),
                              curve: Curves.easeOut,
                            ),
                child: Text(_finishing
                    ? 'Menyiapkan aplikasi…'
                    : last
                        ? 'Mulai sekarang'
                        : 'Lanjut'),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _WelcomeSlideData {
  const _WelcomeSlideData({
    required this.icon,
    required this.color,
    required this.iconColor,
    required this.title,
    required this.description,
  });
  final IconData icon;
  final Color color;
  final Color iconColor;
  final String title;
  final String description;
}

class LoginPage extends StatefulWidget {
  const LoginPage({required this.state, super.key});
  final AppState state;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  bool _register = false;
  bool _busy = false;
  bool _showPassword = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_register && _name.text.trim().isEmpty) {
      _message('Nama orang tua wajib diisi.');
      return;
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
        .hasMatch(_email.text.trim())) {
      _message('Masukkan alamat email yang valid.');
      return;
    }
    if (_password.text.length < 6) {
      _message('Password harus terdiri dari minimal 6 karakter.');
      return;
    }

    setState(() => _busy = true);
    try {
      if (_register) {
        await widget.state.signUp(_email.text, _password.text, _name.text);
        if (mounted) {
          _message('Akun berhasil dibuat. Periksa email jika verifikasi diaktifkan.');
        }
      } else {
        await widget.state.signIn(_email.text, _password.text);
      }
    } catch (error) {
      if (mounted) _message(friendlyAuthError(error));
    }
    if (mounted) setState(() => _busy = false);
  }

  void _message(String text) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(text),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          margin: const EdgeInsets.all(16),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: MoneyUiColors.cream50,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 24, 22, 28),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Image.asset(
                          'assets/branding/kids_money_logo.png',
                          height: 92,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Kids Money',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: MoneyUiColors.forest900,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Belajar mengelola uang bersama keluarga',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: MoneyUiColors.muted,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 23),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: MoneyUiColors.cream200),
                          boxShadow: [
                            BoxShadow(
                              color: MoneyUiColors.forest900.withOpacity(.05),
                              blurRadius: 22,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              _register
                                  ? 'Mulai bersama keluarga'
                                  : 'Selamat datang kembali',
                              style: const TextStyle(
                                color: MoneyUiColors.forest900,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Text(
                              _register
                                  ? 'Buat akun orang tua untuk mendampingi anak belajar mengelola uang.'
                                  : 'Masuk dengan akun orang tua untuk mengelola uang dan kebiasaan finansial anak.',
                              style: const TextStyle(
                                color: MoneyUiColors.muted,
                                fontSize: 13,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 20),
                            if (_register) ...[
                              TextField(
                                controller: _name,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Nama orang tua',
                                  prefixIcon: Icon(Icons.person_outline_rounded),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            TextField(
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autocorrect: false,
                              decoration: const InputDecoration(
                                labelText: 'Email',
                                prefixIcon: Icon(Icons.email_outlined),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _password,
                              obscureText: !_showPassword,
                              autocorrect: false,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _busy ? null : _submit(),
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: const Icon(Icons.lock_outline_rounded),
                                suffixIcon: IconButton(
                                  tooltip: _showPassword
                                      ? 'Sembunyikan password'
                                      : 'Tampilkan password',
                                  onPressed: () => setState(
                                      () => _showPassword = !_showPassword),
                                  icon: Icon(_showPassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              height: 52,
                              child: FilledButton.icon(
                                onPressed: _busy ? null : _submit,
                                icon: _busy
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white),
                                      )
                                    : const Icon(Icons.arrow_forward_rounded),
                                label: Text(_busy
                                    ? 'Menghubungkan…'
                                    : _register
                                        ? 'Buat akun'
                                        : 'Masuk'),
                              ),
                            ),
                            const SizedBox(height: 7),
                            Center(
                              child: TextButton(
                                onPressed: _busy
                                    ? null
                                    : () => setState(
                                        () => _register = !_register),
                                child: Text(_register
                                    ? 'Sudah punya akun? Masuk'
                                    : 'Belum punya akun? Daftar'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        'Ruang belajar uang yang aman untuk keluarga.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: MoneyUiColors.muted, fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class HomePage extends StatelessWidget {
  const HomePage({required this.state, super.key});
  final AppState state;

  @override
  Widget build(BuildContext context) => const HtmlKidsMoneyPage();
}

String friendlyAuthError(Object error) {
  final raw = error.toString().toLowerCase();
  if (raw.contains('socketexception') ||
      raw.contains('failed host lookup') ||
      raw.contains('network is unreachable') ||
      raw.contains('timeout')) {
    return 'Tidak dapat terhubung ke server. Periksa koneksi internet, DNS, atau coba lagi beberapa saat.';
  }
  if (raw.contains('user already registered') || raw.contains('already registered')) {
    return 'Email tersebut sudah terdaftar. Silakan masuk atau gunakan email lain.';
  }
  if (raw.contains('invalid login credentials')) {
    return 'Email atau password tidak sesuai.';
  }
  if (raw.contains('password should be at least')) {
    return 'Password harus terdiri dari minimal 6 karakter.';
  }
  if (raw.contains('email not confirmed')) {
    return 'Email belum dikonfirmasi. Periksa inbox email Anda.';
  }
  if (raw.contains('rate limit')) {
    return 'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.';
  }
  if (raw.contains('invalid api key') ||
      raw.contains('invalid api_key') ||
      raw.contains('apikey') ||
      raw.contains('invalid jwt')) {
    return 'Konfigurasi server aplikasi tidak valid. Silakan beri tahu pengelola aplikasi.';
  }
  if (raw.contains('provider is not enabled') ||
      raw.contains('email signups are disabled')) {
    return 'Pendaftaran email belum diaktifkan di server. Silakan coba lagi nanti.';
  }
  if (raw.contains('failed to fetch') ||
      raw.contains('clientexception') ||
      raw.contains('connection refused')) {
    return 'Server belum dapat dijangkau. Periksa koneksi internet, lalu coba lagi.';
  }
  return 'Pendaftaran belum berhasil. Periksa email dan password, lalu coba lagi.';
}
