import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'application/app_state.dart';
import 'core/config/supabase_config.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/children_repository.dart';
import 'domain/models/kids_money_models.dart';
import 'features/child/child_shell.dart';
import 'features/parent/parent_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SupabaseConfig.validate();

  KidsMoneyRepository repository = LocalKidsMoneyRepository();
  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      anonKey: SupabaseConfig.publishableKey, // ignore: deprecated_member_use
    );
    final client = Supabase.instance.client;
    if (client.auth.currentUser != null) {
      repository = SupabaseKidsMoneyRepository(client);
    }
  }

  final appState = AppState(repository: repository);
  await appState.initialize();

  runApp(KidsMoneyApp(appState: appState));
}

class KidsMoneyApp extends StatefulWidget {
  const KidsMoneyApp({this.appState, super.key});

  final AppState? appState;

  @override
  State<KidsMoneyApp> createState() => _KidsMoneyAppState();
}

class _KidsMoneyAppState extends State<KidsMoneyApp> {
  late final AppState _state;
  late final bool _ownsState;

  @override
  void initState() {
    super.initState();
    _ownsState = widget.appState == null;
    _state = widget.appState ?? AppState();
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

          return MaterialApp(
            title: 'Kids Money',
            debugShowCheckedModeBanner: false,
            theme: isParent ? AppTheme.parentLight() : AppTheme.childLight(),
            home: _state.isLoading && !_state.isInitialized
                ? const _SplashScreen()
                : AnimatedSwitcher(
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 250),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: isParent
                        ? const ParentShell(key: ValueKey('parent-shell'))
                        : const ChildShell(key: ValueKey('child-shell')),
                  ),
          );
        },
      ),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.parentBg,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppColors.brandPrimary),
            SizedBox(height: 16),
            Text(
              'Memuat Kids Money...',
              style: TextStyle(
                color: AppColors.parentTextSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
