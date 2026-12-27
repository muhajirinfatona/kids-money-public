import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/supabase_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/error_messages.dart';
import '../parent/sheets/privacy_help_sheet.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({
    required this.onAuthenticated,
    required this.onDemoLogin,
    super.key,
  });

  final Future<void> Function({bool isNewUser}) onAuthenticated;
  final Future<void> Function() onDemoLogin;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _activationCodeController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _isRegister = false;
  bool _obscurePassword = true;
  bool _acceptedTerms = false;
  bool _isSubmitting = false;
  String? _pendingVerificationEmail;
  String? _errorText;
  String? _infoText;

  @override
  void dispose() {
    _nameController.dispose();
    _activationCodeController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  String _maskEmail(String email) {
    final parts = email.split('@');
    if (parts.length != 2) return email;
    final name = parts.first;
    final visible = name.length <= 2 ? name : name.substring(0, 2);
    return '$visible***@${parts.last}';
  }

  Future<void> _submit() async {
    setState(() {
      _errorText = null;
      _infoText = null;
    });

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (_isRegister && !_acceptedTerms) {
      setState(() {
        _errorText =
            'Setujui Kebijakan Privasi & Syarat Penggunaan sebelum mendaftar.';
      });
      return;
    }

    if (!SupabaseConfig.isConfigured) {
      setState(() {
        _errorText =
            'Layanan akun belum dikonfigurasi pada build ini. Hubungi pengelola aplikasi.';
      });
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final auth = Supabase.instance.client.auth;
      final email = _emailController.text.trim();
      final password = _passwordController.text;

      final wasRegister = _isRegister;
      if (_isRegister) {
        final code = _activationCodeController.text.trim().toUpperCase();
        final isCodeValid = await Supabase.instance.client.rpc(
          'check_activation_code',
          params: {'p_code': code},
        );
        if (isCodeValid != true) {
          if (mounted) {
            setState(() {
              _errorText =
                  'Kode aktivasi tidak valid atau sudah digunakan keluarga lain.';
            });
          }
          return;
        }

        final response = await auth.signUp(
          email: email,
          password: password,
          data: {
            'full_name': _nameController.text.trim(),
            'activation_code': code,
          },
        );
        if (response.session != null) {
          await Supabase.instance.client.rpc(
            'redeem_activation_code',
            params: {'p_code': code},
          );
        }
        if (response.session == null) {
          if (mounted) {
            setState(() {
              _pendingVerificationEmail = email;
              _isRegister = false;
            });
          }
          return;
        }
      } else {
        await auth.signInWithPassword(email: email, password: password);
      }

      await widget.onAuthenticated(isNewUser: wasRegister);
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

  Future<void> _resendVerification() async {
    final email = _pendingVerificationEmail;
    if (email == null || !SupabaseConfig.isConfigured) return;

    setState(() {
      _isSubmitting = true;
      _errorText = null;
      _infoText = null;
    });
    try {
      await Supabase.instance.client.auth.resend(
        type: OtpType.signup,
        email: email,
      );
      if (mounted) {
        setState(() {
          _infoText = 'Email verifikasi telah dikirim ulang.';
        });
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

  Future<void> _showForgotPasswordDialog() async {
    final resetCtrl = TextEditingController(text: _emailController.text.trim());
    String? dialogError;
    bool sending = false;

    await showDialog<void>(
      context: context,
      builder: (dlgCtx) => StatefulBuilder(
        builder: (dlgCtx, setDlgState) => AlertDialog(
          title: const Text('Reset kata sandi'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Masukkan email akun orang tua Anda untuk menerima tautan pemulihan kata sandi.',
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: resetCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  hintText: 'orangtua@email.com',
                ),
              ),
              if (dialogError != null) ...[
                const SizedBox(height: 10),
                Text(
                  dialogError!,
                  style: const TextStyle(
                    color: AppColors.danger,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: sending ? null : () => Navigator.of(dlgCtx).pop(),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: sending
                  ? null
                  : () async {
                      final email = resetCtrl.text.trim();
                      if (!email.contains('@') || !email.contains('.')) {
                        setDlgState(
                          () => dialogError = 'Masukkan alamat email yang valid',
                        );
                        return;
                      }
                      if (!SupabaseConfig.isConfigured) {
                        setDlgState(
                          () => dialogError =
                              'Layanan akun belum dikonfigurasi pada build ini.',
                        );
                        return;
                      }
                      setDlgState(() {
                        sending = true;
                        dialogError = null;
                      });
                      try {
                        await Supabase.instance.client.auth
                            .resetPasswordForEmail(email);
                        if (dlgCtx.mounted) {
                          Navigator.of(dlgCtx).pop();
                        }
                        if (mounted) {
                          setState(() {
                            _infoText =
                                'Jika email terdaftar, tautan reset kata sandi telah dikirim.';
                            _errorText = null;
                          });
                        }
                      } catch (e) {
                        setDlgState(() {
                          sending = false;
                          dialogError = AppErrorFormatter.translate(e);
                        });
                      }
                    },
              child: Text(sending ? 'Mengirim...' : 'Kirim tautan'),
            ),
          ],
        ),
      ),
    );
    resetCtrl.dispose();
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
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Image.asset(
                        'assets/branding/kids_money_logo.png',
                        width: 44,
                        height: 44,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Kids Money', style: AppTextStyles.screenTitle),
                            Text(
                              'Akun orang tua & keluarga',
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                      const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _ThemeDot(color: AppColors.spendBar),
                          SizedBox(width: 5),
                          _ThemeDot(color: AppColors.saveBar),
                          SizedBox(width: 5),
                          _ThemeDot(color: AppColors.shareBar),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (_pendingVerificationEmail != null)
                    _buildVerificationCard()
                  else
                    _buildAuthFormCard(),
                  const SizedBox(height: 16),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 4,
                    children: [
                      TextButton(
                        onPressed: () => showPrivacyPolicySheet(context),
                        child: const Text(
                          'Kebijakan privasi & syarat',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                      const Text('•', style: AppTextStyles.caption),
                      TextButton(
                        onPressed: () => showHelpFaqSheet(context),
                        child: const Text(
                          'Bantuan',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVerificationCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.parentSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.parentBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(
            Icons.mark_email_read_outlined,
            size: 40,
            color: AppColors.brandPrimary,
          ),
          const SizedBox(height: 12),
          const Text(
            'Verifikasi email Anda',
            textAlign: TextAlign.center,
            style: AppTextStyles.screenTitle,
          ),
          const SizedBox(height: 8),
          Text(
            'Tautan verifikasi dikirim ke ${_maskEmail(_pendingVerificationEmail!)}. Buka tautan tersebut lalu kembali masuk.',
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(
              color: AppColors.parentTextSecondary,
            ),
          ),
          if (_infoText != null) ...[
            const SizedBox(height: 12),
            Text(
              _infoText!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.success, fontSize: 12),
            ),
          ],
          if (_errorText != null) ...[
            const SizedBox(height: 12),
            Text(
              _errorText!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.danger, fontSize: 12),
            ),
          ],
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _isSubmitting
                ? null
                : () => setState(() {
                      _pendingVerificationEmail = null;
                      _isRegister = false;
                      _infoText = null;
                      _errorText = null;
                    }),
            child: const Text('Kembali ke halaman masuk'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _isSubmitting ? null : _resendVerification,
            child: const Text('Kirim ulang email verifikasi'),
          ),
        ],
      ),
    );
  }

  Widget _buildAuthFormCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.parentSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.parentBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.parentTextPrimary.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.brandPrimarySoft.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _AuthTabButton(
                      label: 'Masuk',
                      selected: !_isRegister,
                      onTap: () => setState(() {
                        _isRegister = false;
                        _errorText = null;
                        _infoText = null;
                      }),
                    ),
                  ),
                  Expanded(
                    child: _AuthTabButton(
                      label: 'Daftar',
                      selected: _isRegister,
                      onTap: () => setState(() {
                        _isRegister = true;
                        _errorText = null;
                        _infoText = null;
                      }),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              _isRegister ? 'Buat akun keluarga' : 'Selamat datang kembali',
              style: AppTextStyles.sectionTitle,
            ),
            const SizedBox(height: 2),
            Text(
              _isRegister
                  ? 'Kelola uang saku dan impian anak dalam satu tempat.'
                  : 'Masuk untuk memantau dompet dan misi anak.',
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: 16),
            if (_isRegister) ...[
              TextFormField(
                controller: _activationCodeController,
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Kode aktivasi keluarga',
                  hintText: 'KM-2026-0001',
                  helperText: '1 kode hanya berlaku untuk 1 akun keluarga',
                  prefixIcon: Icon(Icons.vpn_key_outlined),
                ),
                validator: (val) {
                  if (!_isRegister) return null;
                  if (val == null || val.trim().length < 4) {
                    return 'Masukkan kode aktivasi dari pembelian Anda';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Nama orang tua atau keluarga',
                  hintText: 'Keluarga Pratama',
                  prefixIcon: Icon(Icons.person_outline_rounded),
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
                if (val == null || !val.contains('@') || !val.contains('.')) {
                  return 'Masukkan alamat email yang valid';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              textInputAction:
                  _isRegister ? TextInputAction.next : TextInputAction.done,
              decoration: InputDecoration(
                labelText: 'Kata sandi',
                helperText: _isRegister ? 'Minimal 6 karakter' : null,
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  tooltip: _obscurePassword
                      ? 'Tampilkan kata sandi'
                      : 'Sembunyikan kata sandi',
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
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
            if (!_isRegister) ...[
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _isSubmitting ? null : _showForgotPasswordDialog,
                  child: const Text(
                    'Lupa kata sandi?',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ),
            ],
            if (_isRegister) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _confirmController,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Konfirmasi kata sandi',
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
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Checkbox(
                    value: _acceptedTerms,
                    onChanged: (v) =>
                        setState(() => _acceptedTerms = v ?? false),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => showPrivacyPolicySheet(context),
                      child: const Text.rich(
                        TextSpan(
                          style: AppTextStyles.caption,
                          children: [
                            TextSpan(text: 'Saya menyetujui '),
                            TextSpan(
                              text: 'Kebijakan Privasi & Syarat Penggunaan',
                              style: TextStyle(
                                color: AppColors.brandPrimary,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (_errorText != null) ...[
              const SizedBox(height: 12),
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
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
            if (_infoText != null) ...[
              const SizedBox(height: 12),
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
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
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
                  : Text(_isRegister ? 'Daftar akun' : 'Masuk'),
            ),
            if (!kReleaseMode) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _isSubmitting ? null : _enterDemo,
                icon: const Icon(Icons.play_circle_outline_rounded),
                label: const Text('Masuk Mode Demo (Tanpa Akun)'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AuthTabButton extends StatelessWidget {
  const _AuthTabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.brandPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTextStyles.body.copyWith(
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.brandPrimary,
          ),
        ),
      ),
    );
  }
}

class _ThemeDot extends StatelessWidget {
  const _ThemeDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}
