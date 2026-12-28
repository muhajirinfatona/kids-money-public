import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kids_money/application/app_state.dart';
import 'package:kids_money/core/utils/error_messages.dart';
import 'package:kids_money/core/utils/formatters.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kids_money/domain/models/kids_money_models.dart';
import 'package:kids_money/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
  });
  group('AppErrorFormatter', () {
    test('translates auth and network errors into clear Indonesian', () {
      expect(
        AppErrorFormatter.translate(
          const AuthException('Invalid login credentials'),
        ),
        contains('Email atau kata sandi salah'),
      );
      expect(
        AppErrorFormatter.translate(
          const AuthException('Email not confirmed'),
        ),
        contains('Email Anda belum dikonfirmasi'),
      );
      expect(
        AppErrorFormatter.translate(
          const AuthException('User already registered'),
        ),
        contains('Email ini sudah terdaftar'),
      );
    });
  });

  group('AppFormat.rupiah', () {
    test('formats Indonesian Rupiah with thousand separators', () {
      expect(AppFormat.rupiah(0), 'Rp0');
      expect(AppFormat.rupiah(50000), 'Rp50.000');
      expect(AppFormat.rupiah(250000), 'Rp250.000');
      expect(AppFormat.rupiah(1000000), 'Rp1.000.000');
    });
  });

  group('AppState core flows', () {
    late AppState state;

    setUp(() async {
      state = AppState();
      await state.initialize();
    });

    test('starts empty without dummy data and supports addChild and updateChild',
        () async {
      expect(state.children, isEmpty);

      await state.addChild(name: 'Athar', age: '8-10', avatar: 'blue');
      expect(state.children.length, 1);
      expect(state.selectedChild.name, 'Athar');

      await state.updateChild(
        childId: state.selectedChild.id,
        name: 'Athar Baru',
        age: '11-13',
        avatar: 'green',
      );
      expect(state.selectedChild.name, 'Athar Baru');
      expect(state.selectedChild.age, '11-13');
      expect(state.selectedChild.avatar, 'green');
    });

    test('addMoney and spendMoney update balance and guard insufficient funds',
        () async {
      await state.addChild(name: 'Athar', age: '8-10', avatar: 'blue');
      final initialSpend = state.selectedBalance.spend;
      await state.addMoney(
        amount: 20000,
        wallet: WalletType.spend,
        description: 'Uang saku tambahan',
      );
      expect(state.selectedBalance.spend, initialSpend + 20000);

      final tooMuch = await state.spendMoney(
        amount: 9999999,
        wallet: WalletType.spend,
        description: 'Beli terlalu mahal',
      );
      expect(tooMuch, isFalse);

      final ok = await state.spendMoney(
        amount: 10000,
        wallet: WalletType.spend,
        description: 'Beli buku tulis',
      );
      expect(ok, isTrue);
      expect(state.selectedBalance.spend, initialSpend + 10000);
    });

    test('mission claim and parent approval credits reward', () async {
      await state.addChild(name: 'Athar', age: '8-10', avatar: 'blue');
      await state.addMission(
        title: 'Cuci piring',
        reward: 15000,
        targetWallet: WalletType.save,
      );
      final mission = state.selectedTasks.firstWhere(
        (t) => t.title == 'Cuci piring',
      );
      final beforeSave = state.selectedBalance.save;

      await state.submitMissionForApproval(mission.id);
      expect(
        state.tasks.firstWhere((t) => t.id == mission.id).status,
        TaskStatus.waitingApproval,
      );

      await state.approveMission(mission.id);
      expect(
        state.tasks.firstWhere((t) => t.id == mission.id).status,
        TaskStatus.completed,
      );
      expect(state.selectedBalance.save, beforeSave + 15000);
    });
  });

  group('KidsMoneyApp widget flow', () {
    testWidgets('shows SplashPage, OnboardingPage, and AuthPage without Demo Mode',
        (tester) async {
      final state = AppState();
      await state.initialize();

      await tester.pumpWidget(
        KidsMoneyApp(appState: state, showOnboarding: true),
      );
      expect(find.text('Kids Money'), findsOneWidget);
      expect(
        find.text('Kelola Uang Keluarga\nLebih Mudah & Seru'),
        findsOneWidget,
      );

      // Wait for SplashPage timer (1400ms) + transition to OnboardingPage
      await tester.pump(const Duration(milliseconds: 1500));
      await tester.pumpAndSettle();

      expect(find.text('Tiga dompet uang saku'), findsOneWidget);
      await tester.tap(find.text('Lewati'));
      await tester.pumpAndSettle();

      // AuthPage is shown with Masuk / Daftar and without Demo Mode
      expect(find.text('Masuk'), findsWidgets);
      expect(find.text('Daftar'), findsOneWidget);
      expect(find.text('Lupa kata sandi?'), findsOneWidget);
      expect(find.text('Masuk Mode Demo (Tanpa Akun)'), findsNothing);

      await tester.tap(find.text('Daftar'));
      await tester.pumpAndSettle();
      expect(find.text('Kode aktivasi keluarga'), findsOneWidget);
    });
  });
}
