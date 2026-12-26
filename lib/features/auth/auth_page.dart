import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/supabase_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/error_messages.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({
    required this.onAuthenticated,
    required this.onDemoLogin,
    super.key,
  });

  final Future<void> Function() onAuthenticated;
  final Future<void> Function() onDemoLogin;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _isRegister = false;
  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String? _errorText;
  String? _infoText;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _errorText = null;
      _infoText = null;
    });

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (!SupabaseConfig.isConfigured) {
      setState(() {
        _errorText =
            'Server akun Supabase belum dikonfigurasi pada build ini. Gunakan tombol "Masuk Mode Demo" di bawah untuk mencoba langsung.';
      });
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final auth = Supabase.instance.client.auth;
      final email = _emailController.text.trim();
      final password = _passwordController.text;

      if (_isRegister) {
        final response = await auth.signUp(
          email: email,
          password: password,
          data: {
            'full_name': _nameController.text.trim(),
          },
        );
        if (response.session == null) {
          if (mounted) {
            setState(() {
              _infoText =
                  'Pendaftaran berhasil! Silakan cek email Anda untuk verifikasi lalu masuk kembali.';
              _isRegister = false;
            });
          }
          return;
        }
      } else {
        await auth.signInWithPassword(email: email, password: password);
      }

      await widget.onAuthenticated();
    } on AuthException catch (e) {
      if (mounted) {
        setState(() => _errorText = AppErrorFormatter.translate(e));
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorText = AppErrorFormatter.translate(e));
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _enterDemo() async {
    setState(() {
      _errorText = null;
      _infoText = null;
      _isSubmitting = true;
    });
    try {
      await widget.onDemoLogin();
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.parentBg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.brandPrimarySoft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.asset(
                            'assets/branding/kids_money_logo.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Kids Money',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppColors.parentTextPrimary,
                              ),
                            ),
                            Text(
                              'Akun Orang Tua & Keluarga',
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.parentSurface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.parentBorder),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SegmentedButton<bool>(
                            segments: const [
                              ButtonSegment(
                                value: false,
                                label: Text('Masuk'),
                                icon: Icon(Icons.login_rounded, size: 18),
                              ),
                              ButtonSegment(
                                value: true,
                                label: Text('Daftar'),
                                icon: Icon(Icons.person_add_rounded, size: 18),
                              ),
                            ],
                            selected: {_isRegister},
                            onSelectionChanged: (selection) {
                              setState(() {
                                _isRegister = selection.first;
                                _errorText = null;
                                _infoText = null;
                              });
                            },
                          ),
                          const SizedBox(height: 18),
                          if (_isRegister) ...[
                            TextFormField(
                              controller: _nameController,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Nama Orang Tua / Keluarga',
                                hintText: 'Contoh: Keluarga Pratama',
                                prefixIcon: Icon(Icons.family_restroom_rounded),
                              ),
                              validator: (val) {
                                if (!_isRegister) return null;
                                if (val == null || val.trim().length < 2) {
                                  return 'Masukkan nama minimal 2 karakter';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                          ],
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Email',
                              hintText: 'orangtua@email.com',
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                            validator: (val) {
                              if (val == null ||
                                  !val.contains('@') ||
                                  !val.contains('.')) {
                                return 'Masukkan alamat email yang valid';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            textInputAction: _isRegister
                                ? TextInputAction.next
                                : TextInputAction.done,
                            decoration: InputDecoration(
                              labelText: 'Kata Sandi',
                              prefixIcon: const Icon(Icons.lock_outline_rounded),
                              suffixIcon: IconButton(
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                            ),
                            validator: (val) {
                              if (val == null || val.length < 6) {
                                return 'Kata sandi minimal 6 karakter';
                              }
                              return null;
                            },
                          ),
                          if (_isRegister) ...[
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _confirmController,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.done,
                              decoration: const InputDecoration(
                                labelText: 'Konfirmasi Kata Sandi',
                                prefixIcon: Icon(Icons.verified_user_outlined),
                              ),
                              validator: (val) {
                                if (!_isRegister) return null;
                                if (val != _passwordController.text) {
                                  return 'Konfirmasi kata sandi tidak cocok';
                                }
                                return null;
                              },
                            ),
                          ],
                          if (_errorText != null) ...[
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.dangerBg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                _errorText!,
                                style: const TextStyle(
                                  color: AppColors.danger,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                          if (_infoText != null) ...[
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.successBg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                _infoText!,
                                style: const TextStyle(
                                  color: AppColors.success,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 18),
                          FilledButton(
                            onPressed: _isSubmitting ? null : _submit,
                            child: _isSubmitting
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    _isRegister ? 'Daftar Akun' : 'Masuk',
                                  ),
                          ),
                          if (!kReleaseMode) ...[
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: _isSubmitting ? null : _enterDemo,
                              icon: const Icon(
                                Icons.play_circle_outline_rounded,
                              ),
                              label: const Text(
                                'Masuk Mode Demo (Tanpa Akun)',
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    SupabaseConfig.isConfigured
                        ? 'Terhubung ke Supabase Auth (HTTPS terenkripsi).'
                        : 'Mode offline/demo aktif. Untuk sinkronisasi cloud, jalankan build dengan --dart-define SUPABASE_URL & SUPABASE_PUBLISHABLE_KEY.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
