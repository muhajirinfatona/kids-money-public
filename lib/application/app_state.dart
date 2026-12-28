import 'package:flutter/widgets.dart';
import '../core/utils/error_messages.dart';
import '../data/repositories/children_repository.dart';
import '../domain/models/kids_money_models.dart';

/// Central reactive application state for Kids Money.
class AppState extends ChangeNotifier {
  AppState({KidsMoneyRepository? repository})
      : _repository = repository ?? LocalKidsMoneyRepository();

  KidsMoneyRepository _repository;

  UserMode mode = UserMode.parent;
  int parentTab = 0;
  int childTab = 0;
  String selectedChildId = 'c_001';

  bool isLoading = false;
  bool isInitialized = false;
  bool isAuthenticated = false;
  bool isDemoMode = false;
  String parentDisplayName = 'Orang Tua';
  String parentAvatar = 'neutral';
  String? errorMessage;

  List<ChildProfile> children = [];
  Map<String, WalletBalance> balances = {};
  List<SavingsGoal> goals = [];
  List<MoneyTransaction> transactions = [];
  List<MoneyTask> tasks = [];
  List<EarningProject> projects = [];
  List<AchievementBadge> badges = [];
  ParentSettings settings = const ParentSettings();

  /// Switches the backing repository (e.g. from local to Supabase after login) and reloads.
  Future<void> switchRepository(KidsMoneyRepository repository) async {
    _repository = repository;
    await initialize();
  }

  /// Loads initial data from the configured repository.
  Future<void> initialize() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final snapshot = await _repository.loadAll();
      children = List<ChildProfile>.from(snapshot.children);
      balances = Map<String, WalletBalance>.from(snapshot.balances);
      goals = List<SavingsGoal>.from(snapshot.goals);
      transactions = List<MoneyTransaction>.from(snapshot.transactions);
      tasks = List<MoneyTask>.from(snapshot.tasks);
      projects = List<EarningProject>.from(snapshot.projects);
      badges = List<AchievementBadge>.from(snapshot.badges);
      settings = snapshot.settings;

      if (children.isEmpty) {
        selectedChildId = '';
      } else if (!children.any((c) => c.id == selectedChildId)) {
        selectedChildId = children.first.id;
      }
      isInitialized = true;
    } catch (e) {
      errorMessage = AppErrorFormatter.translate(e);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  ChildProfile get selectedChild {
    if (children.isEmpty) {
      return const ChildProfile(
        id: '',
        name: 'Anak',
        age: '5-12',
        avatar: 'neutral',
      );
    }
    return children.firstWhere(
      (item) => item.id == selectedChildId,
      orElse: () => children.first,
    );
  }

  WalletBalance get selectedBalance =>
      balances[selectedChildId] ?? const WalletBalance();

  List<SavingsGoal> get selectedGoals =>
      goals.where((g) => g.childId == selectedChildId).toList();

  SavingsGoal? get selectedGoal {
    final list = selectedGoals;
    return list.isEmpty ? null : list.first;
  }

  List<MoneyTransaction> get selectedTransactions =>
      transactions.where((t) => t.childId == selectedChildId).toList();

  List<MoneyTask> get selectedTasks =>
      tasks.where((t) => t.childId == selectedChildId).toList();

  List<EarningProject> get selectedProjects =>
      projects.where((p) => p.childId == selectedChildId).toList();

  int get waitingApprovalCount => tasks
      .where(
        (t) =>
            t.childId == selectedChildId &&
            t.status == TaskStatus.waitingApproval,
      )
      .length;

  int get totalWaitingApprovalCount =>
      tasks.where((t) => t.status == TaskStatus.waitingApproval).length;

  void selectChild(String id) {
    if (selectedChildId == id) return;
    selectedChildId = id;
    notifyListeners();
  }

  void selectParentTab(int index) {
    if (parentTab == index) return;
    parentTab = index;
    notifyListeners();
  }

  void selectChildTab(int index) {
    if (childTab == index) return;
    childTab = index;
    notifyListeners();
  }

  void enterChildMode() {
    mode = UserMode.child;
    childTab = 0;
    notifyListeners();
  }

  bool verifyPin(String pin) => pin.trim() == settings.pin;

  bool enterParentMode({String? pin}) {
    if (pin != null && !verifyPin(pin)) {
      return false;
    }
    mode = UserMode.parent;
    notifyListeners();
    return true;
  }

  Future<void> updateSettings({
    bool? autoSplitIncome,
    int? spendRatio,
    int? saveRatio,
    int? shareRatio,
    bool? requireApprovalForSpend,
    bool? weeklyAllowanceReminder,
  }) async {
    settings = settings.copyWith(
      autoSplitIncome: autoSplitIncome,
      spendRatio: spendRatio,
      saveRatio: saveRatio,
      shareRatio: shareRatio,
      requireApprovalForSpend: requireApprovalForSpend,
      weeklyAllowanceReminder: weeklyAllowanceReminder,
    );
    await _repository.saveSettings(settings);
    notifyListeners();
  }

  Future<bool> updatePin(String currentPin, String newPin) async {
    if (!verifyPin(currentPin)) return false;
    final trimmed = newPin.trim();
    if (trimmed.length != 4 || int.tryParse(trimmed) == null) return false;

    settings = settings.copyWith(pin: trimmed);
    await _repository.saveSettings(settings);
    notifyListeners();
    return true;
  }

  Future<ChildProfile> addChild({
    required String name,
    required String age,
    String avatar = '🧑🏻',
  }) async {
    final created = await _repository.addChild(
      name: name.trim(),
      age: age,
      avatar: avatar,
    );
    children.add(created);
    balances[created.id] = const WalletBalance();
    selectedChildId = created.id;
    notifyListeners();
    return created;
  }

  Future<void> updateChild({
    required String childId,
    required String name,
    required String age,
    required String avatar,
  }) async {
    final cleanName = name.trim();
    await _repository.updateChild(
      childId: childId,
      name: cleanName,
      age: age,
      avatar: avatar,
    );
    final idx = children.indexWhere((c) => c.id == childId);
    if (idx >= 0) {
      children[idx] = children[idx].copyWith(
        name: cleanName,
        age: age,
        avatar: avatar,
      );
      notifyListeners();
    }
  }

  /// Adds money to the selected child's wallet.
  /// When [autoSplit] is true (or [wallet] is null and `settings.autoSplitIncome`
  /// is enabled), splits the amount across Jajan/Tabungan/Berbagi using
  /// `settings` ratios (default 30% / 50% / 20%).
  Future<void> addMoney({
    required int amount,
    required String description,
    WalletType? wallet,
    bool autoSplit = false,
  }) async {
    if (amount <= 0) return;

    final shouldSplit = autoSplit || (wallet == null && settings.autoSplitIncome);
    final current = selectedBalance;
    final now = DateTime.now();

    if (shouldSplit) {
      final totalRatio = settings.totalRatio <= 0 ? 100 : settings.totalRatio;
      final spendPart = (amount * settings.spendRatio / totalRatio).round();
      final sharePart = (amount * settings.shareRatio / totalRatio).round();
      final savePart = amount - spendPart - sharePart;

      final updated = current.copyWith(
        spend: current.spend + spendPart,
        save: current.save + savePart,
        share: current.share + sharePart,
      );
      balances[selectedChildId] = updated;
      await _repository.saveBalance(selectedChildId, updated);

      final tx = MoneyTransaction(
        id: _nextId('tx'),
        childId: selectedChildId,
        description: description,
        amount: amount,
        type: TransactionType.income,
        wallet: WalletType.save,
        createdAt: now,
        note:
            'Bagi otomatis ${settings.spendRatio}/${settings.saveRatio}/${settings.shareRatio}',
      );
      transactions.insert(0, tx);
      await _repository.addTransaction(tx);
    } else {
      final target = wallet ?? WalletType.save;
      final updated = current.add(target, amount);
      balances[selectedChildId] = updated;
      await _repository.saveBalance(selectedChildId, updated);

      final tx = MoneyTransaction(
        id: _nextId('tx'),
        childId: selectedChildId,
        description: description,
        amount: amount,
        type: TransactionType.income,
        wallet: target,
        createdAt: now,
      );
      transactions.insert(0, tx);
      await _repository.addTransaction(tx);
    }

    notifyListeners();
  }

  /// Backward-compatible alias for adding income.
  Future<void> addIncome(int amount, {WalletType wallet = WalletType.save}) =>
      addMoney(
        amount: amount,
        description: 'Tambah saldo ${wallet.label}',
        wallet: wallet,
      );

  Future<bool> spendMoney({
    required int amount,
    required String description,
    WalletType wallet = WalletType.spend,
  }) async {
    if (amount <= 0) return false;
    final current = selectedBalance;
    if (current.amountFor(wallet) < amount) return false;

    final updated = current.subtract(wallet, amount);
    balances[selectedChildId] = updated;
    await _repository.saveBalance(selectedChildId, updated);

    final tx = MoneyTransaction(
      id: _nextId('tx'),
      childId: selectedChildId,
      description: description,
      amount: amount,
      type: TransactionType.expense,
      wallet: wallet,
      createdAt: DateTime.now(),
    );
    transactions.insert(0, tx);
    await _repository.addTransaction(tx);
    notifyListeners();
    return true;
  }

  Future<bool> transferBetweenWallets({
    required WalletType from,
    required WalletType to,
    required int amount,
    String? note,
  }) async {
    if (amount <= 0 || from == to) return false;
    final current = selectedBalance;
    if (current.amountFor(from) < amount) return false;

    final updated = current.subtract(from, amount).add(to, amount);
    balances[selectedChildId] = updated;
    await _repository.saveBalance(selectedChildId, updated);

    final tx = MoneyTransaction(
      id: _nextId('tx'),
      childId: selectedChildId,
      description: 'Pindah dari ${from.label} ke ${to.label}',
      amount: amount,
      type: TransactionType.transfer,
      wallet: from,
      targetWallet: to,
      createdAt: DateTime.now(),
      note: note,
    );
    transactions.insert(0, tx);
    await _repository.addTransaction(tx);
    notifyListeners();
    return true;
  }

  Future<void> addGoal({
    required String title,
    required int target,
    String icon = '🎯',
  }) async {
    if (title.trim().isEmpty || target <= 0) return;
    final goal = SavingsGoal(
      id: _nextId('g'),
      childId: selectedChildId,
      title: title.trim(),
      current: 0,
      target: target,
      icon: icon,
      createdAt: DateTime.now(),
    );
    goals.add(goal);
    await _repository.saveGoal(goal);
    notifyListeners();
  }

  Future<bool> fundGoal({
    required String goalId,
    required int amount,
    WalletType fromWallet = WalletType.save,
  }) async {
    if (amount <= 0) return false;
    final idx = goals.indexWhere((g) => g.id == goalId);
    if (idx < 0) return false;

    final current = selectedBalance;
    if (current.amountFor(fromWallet) < amount) return false;

    final goal = goals[idx];
    final updatedGoal = goal.copyWith(current: goal.current + amount);
    goals[idx] = updatedGoal;

    final updatedBalance = current.subtract(fromWallet, amount);
    balances[selectedChildId] = updatedBalance;

    await _repository.saveGoal(updatedGoal);
    await _repository.saveBalance(selectedChildId, updatedBalance);

    final tx = MoneyTransaction(
      id: _nextId('tx'),
      childId: selectedChildId,
      description: 'Isi target: ${goal.title}',
      amount: amount,
      type: TransactionType.expense,
      wallet: fromWallet,
      createdAt: DateTime.now(),
    );
    transactions.insert(0, tx);
    await _repository.addTransaction(tx);
    notifyListeners();
    return true;
  }

  Future<void> addMission({
    required String title,
    String description = '',
    required int reward,
    WalletType targetWallet = WalletType.save,
  }) async {
    if (title.trim().isEmpty || reward <= 0) return;
    final task = MoneyTask(
      id: _nextId('t'),
      childId: selectedChildId,
      title: title.trim(),
      description: description.trim(),
      reward: reward,
      targetWallet: targetWallet,
      status: TaskStatus.active,
      createdAt: DateTime.now(),
    );
    tasks.insert(0, task);
    await _repository.saveTask(task);
    notifyListeners();
  }

  Future<void> submitMissionForApproval(String taskId) async {
    final idx = tasks.indexWhere((t) => t.id == taskId);
    if (idx < 0) return;

    final updated = tasks[idx].copyWith(
      status: TaskStatus.waitingApproval,
      submittedAt: DateTime.now(),
    );
    tasks[idx] = updated;
    await _repository.saveTask(updated);
    notifyListeners();
  }

  Future<void> approveMission(String taskId, {String? note}) async {
    final idx = tasks.indexWhere((t) => t.id == taskId);
    if (idx < 0) return;

    final task = tasks[idx];
    if (task.status == TaskStatus.completed) return;

    final updatedTask = task.copyWith(
      status: TaskStatus.completed,
      reviewedAt: DateTime.now(),
      reviewNote: note,
    );
    tasks[idx] = updatedTask;
    await _repository.saveTask(updatedTask);

    final currentBalance = balances[task.childId] ?? const WalletBalance();
    final updatedBalance = currentBalance.add(task.targetWallet, task.reward);
    balances[task.childId] = updatedBalance;
    await _repository.saveBalance(task.childId, updatedBalance);

    final tx = MoneyTransaction(
      id: _nextId('tx'),
      childId: task.childId,
      description: 'Hadiah misi: ${task.title}',
      amount: task.reward,
      type: TransactionType.income,
      wallet: task.targetWallet,
      createdAt: DateTime.now(),
      note: note,
    );
    transactions.insert(0, tx);
    await _repository.addTransaction(tx);
    notifyListeners();
  }

  Future<void> rejectMission(String taskId, {String? note}) async {
    final idx = tasks.indexWhere((t) => t.id == taskId);
    if (idx < 0) return;

    final updated = tasks[idx].copyWith(
      status: TaskStatus.rejected,
      reviewedAt: DateTime.now(),
      reviewNote: note,
    );
    tasks[idx] = updated;
    await _repository.saveTask(updated);
    notifyListeners();
  }

  Future<void> addEarningProject({
    required String title,
    String description = '',
    required int targetEarning,
  }) async {
    if (title.trim().isEmpty || targetEarning <= 0) return;
    final project = EarningProject(
      id: _nextId('p'),
      childId: selectedChildId,
      title: title.trim(),
      description: description.trim(),
      targetEarning: targetEarning,
      earned: 0,
      status: EarningProjectStatus.idea,
      createdAt: DateTime.now(),
    );
    projects.insert(0, project);
    await _repository.saveProject(project);
    notifyListeners();
  }

  /// Helps children evaluate whether a purchase is wise before spending.
  PurchaseEvaluation evaluatePurchase({
    required int price,
    required String itemName,
    WalletType wallet = WalletType.spend,
  }) {
    final available = selectedBalance.amountFor(wallet);
    final remaining = available - price;
    final canAfford = remaining >= 0;
    final isBigPurchase = price >= (available * 0.5) && available > 0;
    final needsThinking = !canAfford || isBigPurchase;

    String message;
    if (!canAfford) {
      message =
          'Saldo ${wallet.label} belum cukup untuk "$itemName". Yuk kumpulkan dulu atau selesaikan misi!';
    } else if (isBigPurchase) {
      message =
          'Harga "$itemName" memakai lebih dari separuh saldo ${wallet.label}. Coba pikirkan 1 hari lagi, apakah benar-benar butuh?';
    } else {
      message =
          'Saldo ${wallet.label} cukup untuk "$itemName" dan masih tersisa untuk kebutuhan lain.';
    }

    return PurchaseEvaluation(
      canAfford: canAfford,
      remainingAfter: remaining,
      message: message,
      isBigPurchase: isBigPurchase,
      needsThinking: needsThinking,
    );
  }

  void enterAuthenticatedSession({
    bool demoMode = false,
    String? parentName,
    String? parentAvatar,
  }) {
    isAuthenticated = true;
    isDemoMode = demoMode;
    if (parentName != null && parentName.trim().isNotEmpty) {
      parentDisplayName = parentName.trim();
    } else if (demoMode) {
      parentDisplayName = 'Keluarga Demo';
    }
    if (parentAvatar != null && parentAvatar.trim().isNotEmpty) {
      this.parentAvatar = parentAvatar.trim();
    }
    notifyListeners();
  }

  void updateParentProfile({
    required String name,
    required String avatar,
  }) {
    final trimmed = name.trim();
    if (trimmed.isNotEmpty) {
      parentDisplayName = trimmed;
    }
    parentAvatar = avatar;
    notifyListeners();
  }

  Future<void> signOut({Future<void> Function()? onRemoteSignOut}) async {
    if (onRemoteSignOut != null) {
      await onRemoteSignOut();
    }
    isAuthenticated = false;
    isDemoMode = false;
    mode = UserMode.parent;
    parentTab = 0;
    childTab = 0;
    children = [];
    balances = {};
    goals = [];
    transactions = [];
    tasks = [];
    projects = [];
    badges = [];
    selectedChildId = '';
    notifyListeners();
  }

  String _nextId(String prefix) =>
      '${prefix}_${DateTime.now().microsecondsSinceEpoch}';
}

/// InheritedNotifier scope for providing [AppState] down the widget tree.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope tidak ditemukan di widget tree.');
    return scope!.notifier!;
  }

  static AppState? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()?.notifier;
}
