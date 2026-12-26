import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'application/app_state.dart';
import 'core/config/supabase_config.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/children_repository.dart';
import 'domain/models/kids_money_models.dart';
import 'features/auth/auth_page.dart';
import 'features/auth/onboarding_page.dart';
import 'features/auth/splash_page.dart';
import 'features/child/child_shell.dart';
import 'features/parent/parent_shell.dart';

const _kOnboardingSeenKey = 'kids_money_onboarding_seen_v2';

String _resolveParentName(User? user) {
  final fullName = user?.userMetadata?['full_name']?.toString().trim() ?? '';
  if (fullName.isNotEmpty) return fullName;
  final email = user?.email ?? '';
  if (email.contains('@')) {
    final prefix = email.split('@').first.trim();
    if (prefix.isNotEmpty) return prefix;
  }
  return 'Orang Tua';
}

String? _resolveParentAvatar(User? user) {
  final avatar = user?.userMetadata?['avatar']?.toString().trim() ?? '';
  return avatar.isEmpty ? null : avatar;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SupabaseConfig.validate();

  KidsMoneyRepository repository = LocalKidsMoneyRepository();
  var hasActiveSession = false;

  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      anonKey: SupabaseConfig.publishableKey, // ignore: deprecated_member_use
    );
    final client = Supabase.instance.client;
    if (client.auth.currentUser != null) {
      repository = SupabaseKidsMoneyRepository(client);
      hasActiveSession = true;
    }
  }

  final prefs = await SharedPreferences.getInstance();
  final onboardingSeen = prefs.getBool(_kOnboardingSeenKey) ?? false;

  final appState = AppState(repository: repository);
  await appState.initialize();
  if (hasActiveSession) {
    final user = Supabase.instance.client.auth.currentUser;
    appState.enterAuthenticatedSession(
      demoMode: false,
      parentName: _resolveParentName(user),
      parentAvatar: _resolveParentAvatar(user),
    );
  }

  runApp(
    KidsMoneyApp(
      appState: appState,
      showOnboarding: !hasActiveSession && !onboardingSeen,
    ),
  );
}

class KidsMoneyApp extends StatefulWidget {
  const KidsMoneyApp({
    this.appState,
    this.skipSplash = false,
    this.showOnboarding = false,
    super.key,
  });

  final AppState? appState;
  final bool skipSplash;
  final bool showOnboarding;

  @override
  State<KidsMoneyApp> createState() => _KidsMoneyAppState();
}

class _KidsMoneyAppState extends State<KidsMoneyApp> {
  late final AppState _state;
  late final bool _ownsState;
  late bool _showSplash;
  late bool _showOnboarding;
  bool _sawOnboardingThisSession = false;

  @override
  void initState() {
    super.initState();
    _ownsState = widget.appState == null;
    _state = widget.appState ?? AppState();
    _showSplash = !widget.skipSplash;
    _showOnboarding = widget.showOnboarding;
    if (!_state.isInitialized && !_state.isLoading) {
      _state.initialize();
    }
  }

  @override
  void dispose() {
    if (_ownsState) {
      _state.dispose();
    }
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    _sawOnboardingThisSession = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kOnboardingSeenKey, true);
    } catch (_) {
      // Abaikan jika penyimpanan lokal belum tersedia (misalnya di test).
    }
    if (mounted) {
      setState(() => _showOnboarding = false);
    }
  }

  Future<void> _onAuthenticated({bool isNewUser = false}) async {
    String? resolvedName;
    String? resolvedAvatar;
    if (SupabaseConfig.isConfigured) {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;
      if (user != null) {
        resolvedName = _resolveParentName(user);
        resolvedAvatar = _resolveParentAvatar(user);
        final remoteState = AppState(
          repository: SupabaseKidsMoneyRepository(client),
        );
        await remoteState.initialize();
        if (remoteState.errorMessage != null) {
          _state.errorMessage = remoteState.errorMessage;
        } else if (remoteState.children.isNotEmpty) {
          _state.children = remoteState.children;
          _state.balances = remoteState.balances;
          _state.goals = remoteState.goals;
          _state.transactions = remoteState.transactions;
          _state.tasks = remoteState.tasks;
          _state.projects = remoteState.projects;
          _state.selectedChildId = remoteState.selectedChildId;
        }
      }
    }
    _state.enterAuthenticatedSession(
      demoMode: false,
      parentName: resolvedName,
      parentAvatar: resolvedAvatar,
    );
    if (isNewUser && !_sawOnboardingThisSession && mounted) {
      setState(() => _showOnboarding = true);
    }
  }

  Future<void> _onDemoLogin() async {
    if (!_state.isInitialized) {
      await _state.initialize();
    }
    _state.enterAuthenticatedSession(demoMode: true);
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: AnimatedBuilder(
        animation: _state,
        builder: (context, _) {
          final isParent = _state.mode == UserMode.parent;
          final reduceMotion =
              MediaQuery.maybeDisableAnimationsOf(context) ?? false;

          Widget home;
          if (_showSplash) {
            home = SplashPage(
              key: const ValueKey('splash-page'),
              onFinished: () {
                if (mounted) {
                  setState(() => _showSplash = false);
                }
              },
            );
          } else if (_state.errorMessage != null && !_state.isInitialized) {
            home = _StartupErrorPage(
              key: const ValueKey('startup-error-page'),
              message: _state.errorMessage!,
              onRetry: () => _state.initialize(),
            );
          } else if (_showOnboarding) {
            home = OnboardingPage(
              key: const ValueKey('onboarding-page'),
              onFinished: _completeOnboarding,
            );
          } else if (!_state.isAuthenticated) {
            home = AuthPage(
              key: const ValueKey('auth-page'),
              onAuthenticated: _onAuthenticated,
              onDemoLogin: _onDemoLogin,
            );
          } else {
            home = isParent
                ? const ParentShell(key: ValueKey('parent-shell'))
                : const ChildShell(key: ValueKey('child-shell'));
          }

          return MaterialApp(
            title: 'Kids Money',
            debugShowCheckedModeBanner: false,
            theme: isParent ? AppTheme.parentLight() : AppTheme.childLight(),
            home: AnimatedSwitcher(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 250),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: home,
            ),
          );
        },
      ),
    );
  }
}

class _StartupErrorPage extends StatelessWidget {
  const _StartupErrorPage({
    required this.message,
    required this.onRetry,
    super.key,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.parentBg,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.wifi_off_rounded,
                    size: 48,
                    color: AppColors.parentTextMuted,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Gagal memuat data keluarga',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.screenTitle,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.parentTextSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: onRetry,
                      child: const Text('Coba lagi'),
                    ),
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
