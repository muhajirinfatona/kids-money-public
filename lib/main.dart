import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'application/app_state.dart';
import 'core/config/supabase_config.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/children_repository.dart';
import 'domain/models/kids_money_models.dart';
import 'features/auth/auth_page.dart';
import 'features/auth/splash_page.dart';
import 'features/child/child_shell.dart';
import 'features/parent/parent_shell.dart';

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

  final appState = AppState(repository: repository);
  await appState.initialize();
  if (hasActiveSession) {
    appState.enterAuthenticatedSession(demoMode: false);
  }

  runApp(KidsMoneyApp(appState: appState));
}

class KidsMoneyApp extends StatefulWidget {
  const KidsMoneyApp({
    this.appState,
    this.skipSplash = false,
    super.key,
  });

  final AppState? appState;
  final bool skipSplash;

  @override
  State<KidsMoneyApp> createState() => _KidsMoneyAppState();
}

class _KidsMoneyAppState extends State<KidsMoneyApp> {
  late final AppState _state;
  late final bool _ownsState;
  late bool _showSplash;

  @override
  void initState() {
    super.initState();
    _ownsState = widget.appState == null;
    _state = widget.appState ?? AppState();
    _showSplash = !widget.skipSplash;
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

  Future<void> _onAuthenticated() async {
    if (SupabaseConfig.isConfigured) {
      final client = Supabase.instance.client;
      if (client.auth.currentUser != null) {
        final remoteState = AppState(
          repository: SupabaseKidsMoneyRepository(client),
        );
        await remoteState.initialize();
        // Sync loaded children/settings into current state if needed.
        if (remoteState.children.isNotEmpty) {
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
    _state.enterAuthenticatedSession(demoMode: false);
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
