import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/models/kids_money_models.dart';

/// Backward-compatible repository for basic `children` table operations.
class ChildrenRepository {
  ChildrenRepository(this.client);
  final SupabaseClient client;

  Future<List<Map<String, dynamic>>> listMine() async {
    final response = await client
        .from('children')
        .select('id, name, age_group, avatar, created_at')
        .order('created_at');
    return List<Map<String, dynamic>>.from(response);
  }

  Future<Map<String, dynamic>> create({
    required String name,
    required String ageGroup,
    String avatar = '🧑🏻',
  }) async {
    final user = client.auth.currentUser;
    if (user == null) {
      throw StateError('Login diperlukan sebelum membuat profil anak.');
    }
    final response = await client
        .from('children')
        .insert({
          'user_id': user.id,
          'name': name,
          'age_group': ageGroup,
          'avatar': avatar,
        })
        .select()
        .single();
    return Map<String, dynamic>.from(response);
  }
}

/// Complete snapshot of all Kids Money domain data.
class KidsMoneySnapshot {
  const KidsMoneySnapshot({
    required this.children,
    required this.balances,
    required this.goals,
    required this.transactions,
    required this.tasks,
    required this.projects,
    required this.badges,
    required this.settings,
  });

  final List<ChildProfile> children;
  final Map<String, WalletBalance> balances;
  final List<SavingsGoal> goals;
  final List<MoneyTransaction> transactions;
  final List<MoneyTask> tasks;
  final List<EarningProject> projects;
  final List<AchievementBadge> badges;
  final ParentSettings settings;
}

/// Contract for loading and persisting Kids Money data.
abstract class KidsMoneyRepository {
  Future<KidsMoneySnapshot> loadAll();

  Future<ChildProfile> addChild({
    required String name,
    required String age,
    required String avatar,
  });

  Future<void> updateChild({
    required String childId,
    required String name,
    required String age,
    required String avatar,
  });

  Future<void> saveBalance(String childId, WalletBalance balance);
  Future<void> addTransaction(MoneyTransaction transaction);
  Future<void> saveGoal(SavingsGoal goal);
  Future<void> saveTask(MoneyTask task);
  Future<void> saveProject(EarningProject project);
  Future<void> saveSettings(ParentSettings settings);
}

/// In-memory repository starting empty (no dummy data).
class LocalKidsMoneyRepository implements KidsMoneyRepository {
  LocalKidsMoneyRepository() {
    _children = [];
    _balances = {};
    _goals = [];
    _transactions = [];
    _tasks = [];
    _projects = [];
    _badges = [];
    _settings = const ParentSettings();
  }

  late List<ChildProfile> _children;
  late Map<String, WalletBalance> _balances;
  late List<SavingsGoal> _goals;
  late List<MoneyTransaction> _transactions;
  late List<MoneyTask> _tasks;
  late List<EarningProject> _projects;
  late List<AchievementBadge> _badges;
  late ParentSettings _settings;

  @override
  Future<KidsMoneySnapshot> loadAll() async {
    return KidsMoneySnapshot(
      children: List.unmodifiable(_children),
      balances: Map.unmodifiable(_balances),
      goals: List.unmodifiable(_goals),
      transactions: List.unmodifiable(_transactions),
      tasks: List.unmodifiable(_tasks),
      projects: List.unmodifiable(_projects),
      badges: List.unmodifiable(_badges),
      settings: _settings,
    );
  }

  @override
  Future<ChildProfile> addChild({
    required String name,
    required String age,
    required String avatar,
  }) async {
    final child = ChildProfile(
      id: 'c_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      age: age,
      avatar: avatar,
    );
    _children.add(child);
    _balances[child.id] = const WalletBalance();
    return child;
  }

  @override
  Future<void> updateChild({
    required String childId,
    required String name,
    required String age,
    required String avatar,
  }) async {
    final idx = _children.indexWhere((c) => c.id == childId);
    if (idx >= 0) {
      _children[idx] = _children[idx].copyWith(
        name: name,
        age: age,
        avatar: avatar,
      );
    }
  }

  @override
  Future<void> saveBalance(String childId, WalletBalance balance) async {
    _balances[childId] = balance;
  }

  @override
  Future<void> addTransaction(MoneyTransaction transaction) async {
    _transactions.insert(0, transaction);
  }

  @override
  Future<void> saveGoal(SavingsGoal goal) async {
    final idx = _goals.indexWhere((g) => g.id == goal.id);
    if (idx >= 0) {
      _goals[idx] = goal;
    } else {
      _goals.add(goal);
    }
  }

  @override
  Future<void> saveTask(MoneyTask task) async {
    final idx = _tasks.indexWhere((t) => t.id == task.id);
    if (idx >= 0) {
      _tasks[idx] = task;
    } else {
      _tasks.insert(0, task);
    }
  }

  @override
  Future<void> saveProject(EarningProject project) async {
    final idx = _projects.indexWhere((p) => p.id == project.id);
    if (idx >= 0) {
      _projects[idx] = project;
    } else {
      _projects.insert(0, project);
    }
  }

  @override
  Future<void> saveSettings(ParentSettings settings) async {
    _settings = settings;
  }
}

/// Supabase-backed repository wrapping `children`, `wallets`, `transactions`,
/// `savings_goals`, `tasks`, and `earning_projects`.
class SupabaseKidsMoneyRepository implements KidsMoneyRepository {
  SupabaseKidsMoneyRepository(this.client);

  final SupabaseClient client;

  @override
  Future<KidsMoneySnapshot> loadAll() async {
    final childrenRows = await client
        .from('children')
        .select('id, name, age_group, avatar, created_at')
        .order('created_at');
    final children = (childrenRows as List)
        .map((row) => ChildProfile.fromMap(Map<String, dynamic>.from(row)))
        .toList();

    final walletRows = await client.from('wallets').select();
    final balances = <String, WalletBalance>{
      for (final c in children) c.id: const WalletBalance(),
    };
    for (final raw in (walletRows as List)) {
      final row = Map<String, dynamic>.from(raw);
      final childId = row['child_id']?.toString() ?? '';
      if (childId.isNotEmpty) {
        balances[childId] = WalletBalance.fromMap(row);
      }
    }

    final goalRows =
        await client.from('savings_goals').select().order('created_at');
    final goals = (goalRows as List)
        .map((row) => SavingsGoal.fromMap(Map<String, dynamic>.from(row)))
        .toList();

    final txRows = await client
        .from('transactions')
        .select()
        .order('created_at', ascending: false);
    final transactions = (txRows as List)
        .map((row) => MoneyTransaction.fromMap(Map<String, dynamic>.from(row)))
        .toList();

    final taskRows = await client
        .from('tasks')
        .select()
        .order('created_at', ascending: false);
    final tasks = (taskRows as List)
        .map((row) => MoneyTask.fromMap(Map<String, dynamic>.from(row)))
        .toList();

    final projectRows = await client
        .from('earning_projects')
        .select()
        .order('created_at', ascending: false);
    final projects = (projectRows as List)
        .map((row) => EarningProject.fromMap(Map<String, dynamic>.from(row)))
        .toList();

    return KidsMoneySnapshot(
      children: children,
      balances: balances,
      goals: goals,
      transactions: transactions,
      tasks: tasks,
      projects: projects,
      badges: const [],
      settings: const ParentSettings(),
    );
  }

  @override
  Future<ChildProfile> addChild({
    required String name,
    required String age,
    required String avatar,
  }) async {
    final user = client.auth.currentUser;
    if (user == null) {
      throw StateError('Login diperlukan sebelum membuat profil anak.');
    }
    final inserted = await client
        .from('children')
        .insert({
          'user_id': user.id,
          'name': name,
          'age_group': age,
          'avatar': avatar,
        })
        .select()
        .single();
    final child = ChildProfile.fromMap(Map<String, dynamic>.from(inserted));
    await saveBalance(child.id, const WalletBalance());
    return child;
  }

  @override
  Future<void> updateChild({
    required String childId,
    required String name,
    required String age,
    required String avatar,
  }) async {
    await client.from('children').update({
      'name': name,
      'age_group': age,
      'avatar': avatar,
    }).eq('id', childId);
  }

  @override
  Future<void> saveBalance(String childId, WalletBalance balance) async {
    await client.from('wallets').upsert({
      'child_id': childId,
      'spend': balance.spend,
      'save': balance.save,
      'share': balance.share,
    });
  }

  @override
  Future<void> addTransaction(MoneyTransaction transaction) async {
    await client.from('transactions').insert(transaction.toMap());
  }

  @override
  Future<void> saveGoal(SavingsGoal goal) async {
    await client.from('savings_goals').upsert(goal.toMap());
  }

  @override
  Future<void> saveTask(MoneyTask task) async {
    await client.from('tasks').upsert(task.toMap());
  }

  @override
  Future<void> saveProject(EarningProject project) async {
    await client.from('earning_projects').upsert(project.toMap());
  }

  @override
  Future<void> saveSettings(ParentSettings settings) async {
    // Parent settings can be persisted to a `parent_settings` table when enabled.
  }
}
