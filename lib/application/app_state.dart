import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/money_repository.dart';
import '../domain/models/kids_money_models.dart';

class AppState extends ChangeNotifier {
  AppState({SupabaseClient? client}) : _client = client, auth = client == null ? null : AuthRepository(client), data = client == null ? null : MoneyRepository(client) {
    if (_client != null) {
      _session = _client!.auth.currentSession;
      if (_session != null) load();
      _client!.auth.onAuthStateChange.listen((event) {
        _session = event.session;
        if (_session != null) load();
        notifyListeners();
      });
    }
  }

  final SupabaseClient? _client;
  final AuthRepository? auth;
  final MoneyRepository? data;
  Session? _session;
  bool loading = false;
  String? error;
  String entitlementStatus = 'trialing';
  DateTime? trialStartedAt;
  DateTime? premiumGrantedAt;
  UserMode mode = UserMode.parent;
  int parentTab = 0;
  int childTab = 0;
  String selectedChildId = 'local-1';
  List<ChildProfile> children = const [ChildProfile(id: 'local-1', name: 'Raka', age: '8-10', avatar: '🧑🏻')];
  final balances = <String, WalletBalance>{'local-1': const WalletBalance(spend: 50000, save: 150000, share: 50000)};
  final goals = <String, List<SavingsGoal>>{};
  final transactions = <String, List<MoneyTransaction>>{};
  final tasks = <String, List<MoneyTask>>{};

  bool get isConfigured => _client != null;
  bool get isSignedIn => _session != null;
  bool get isPremium => entitlementStatus == 'premium';
  int get trialDaysRemaining {
    if (trialStartedAt == null || isPremium) return 0;
    final remaining = trialStartedAt!.add(const Duration(days: 3)).difference(DateTime.now()).inHours;
    return remaining <= 0 ? 0 : (remaining / 24).ceil();
  }
  bool get hasAccess => isPremium || (entitlementStatus == 'trialing' && trialDaysRemaining > 0);
  String get accessLabel => isPremium ? 'Premium selamanya' : hasAccess ? 'Trial gratis tersisa $trialDaysRemaining hari' : 'Trial berakhir';
  ChildProfile get selectedChild => children.firstWhere((item) => item.id == selectedChildId, orElse: () => children.first);
  WalletBalance get selectedBalance => balances[selectedChildId] ?? const WalletBalance();
  SavingsGoal? get selectedGoal => (goals[selectedChildId] ?? const <SavingsGoal>[]).firstOrNull;

  Future<void> load() async {
    if (data == null || !isSignedIn) return;
    loading = true; error = null; notifyListeners();
    try {
      final access = await data!.entitlement();
      entitlementStatus = access['status'] as String? ?? 'trialing';
      trialStartedAt = DateTime.tryParse(access['trial_started_at']?.toString() ?? '');
      premiumGrantedAt = DateTime.tryParse(access['premium_granted_at']?.toString() ?? '');
      children = await data!.children();
      if (children.isNotEmpty) selectedChildId = children.first.id;
      for (final child in children) {
        balances[child.id] = await data!.balance(child.id);
        transactions[child.id] = await data!.transactions(child.id);
        tasks[child.id] = await data!.tasks(child.id);
        goals[child.id] = await data!.goals(child.id);
      }
    } catch (e) { error = 'Data belum dapat dimuat: $e'; }
    loading = false; notifyListeners();
  }

  Future<void> signIn(String email, String password) async { await auth!.signIn(email, password); }
  Future<void> signUp(String email, String password, String name) async { await auth!.signUp(email, password, name); }
  Future<void> signOut() async { await auth?.signOut(); mode = UserMode.parent; entitlementStatus = 'trialing'; trialStartedAt = null; premiumGrantedAt = null; notifyListeners(); }

  Future<void> addChild(String name, String age, String avatar) async {
    if (data != null && isSignedIn) { final child = await data!.createChild(name: name, age: age, avatar: avatar); children = [...children, child]; balances[child.id] = const WalletBalance(); selectedChildId = child.id; }
    else { final child = ChildProfile(id: 'local-${children.length + 1}', name: name, age: age, avatar: avatar); children = [...children, child]; balances[child.id] = const WalletBalance(); selectedChildId = child.id; }
    notifyListeners();
  }

  Future<void> addTransaction({required String description, required int amount, required WalletType wallet, required TransactionType type}) async {
    final cleanDescription = description.trim();
    if (cleanDescription.isEmpty || cleanDescription.length > 240) {
      throw ArgumentError('Deskripsi wajib diisi dan maksimal 240 karakter.');
    }
    if (amount <= 0) throw ArgumentError('Nominal harus lebih besar dari nol.');
    final current = selectedBalance;
    final delta = type == TransactionType.income ? amount : -amount;
    final walletBalance = switch (wallet) {
      WalletType.spend => current.spend,
      WalletType.save => current.save,
      WalletType.share => current.share,
    };
    if (type == TransactionType.expense && walletBalance < amount) {
      throw StateError('Saldo ${wallet.name} tidak mencukupi.');
    }
    if (data != null && isSignedIn) {
      await data!.addTransaction(childId: selectedChildId, description: cleanDescription, amount: amount, wallet: wallet, type: type);
    }
    balances[selectedChildId] = switch (wallet) {
      WalletType.spend => current.copyWith(spend: current.spend + delta),
      WalletType.save => current.copyWith(save: current.save + delta),
      WalletType.share => current.copyWith(share: current.share + delta),
    };
    final transaction = MoneyTransaction(id: DateTime.now().toIso8601String(), description: cleanDescription, amount: amount, type: type, wallet: wallet);
    transactions[selectedChildId] = [transaction, ...(transactions[selectedChildId] ?? const [])];
    notifyListeners();
  }

  Future<void> addTask(String title, int reward) async {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty || cleanTitle.length > 120) throw ArgumentError('Judul misi wajib diisi dan maksimal 120 karakter.');
    if (reward <= 0) throw ArgumentError('Imbalan harus lebih besar dari nol.');
    if (data != null && isSignedIn) await data!.createTask(childId: selectedChildId, title: cleanTitle, reward: reward);
    final task = MoneyTask(id: DateTime.now().toIso8601String(), title: cleanTitle, reward: reward, status: TaskStatus.active);
    tasks[selectedChildId] = [task, ...(tasks[selectedChildId] ?? const [])];
    notifyListeners();
  }

  Future<void> addGoal(String title, int target) async {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty || cleanTitle.length > 120) throw ArgumentError('Nama target wajib diisi dan maksimal 120 karakter.');
    if (target <= 0) throw ArgumentError('Nominal target harus lebih besar dari nol.');
    if (data != null && isSignedIn) await data!.createGoal(childId: selectedChildId, title: cleanTitle, target: target);
    final goal = SavingsGoal(id: DateTime.now().toIso8601String(), title: cleanTitle, current: 0, target: target);
    goals[selectedChildId] = [goal, ...(goals[selectedChildId] ?? const [])];
    notifyListeners();
  }

  void selectChild(String id) { selectedChildId = id; notifyListeners(); }
  void enterChildMode() { mode = UserMode.child; notifyListeners(); }
  void enterParentMode() { mode = UserMode.parent; notifyListeners(); }
}

extension FirstOrNull<T> on Iterable<T> { T? get firstOrNull => isEmpty ? null : first; }
