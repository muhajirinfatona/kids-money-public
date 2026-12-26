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

  Future<void> saveBalance(String childId, WalletBalance balance);
  Future<void> addTransaction(MoneyTransaction transaction);
  Future<void> saveGoal(SavingsGoal goal);
  Future<void> saveTask(MoneyTask task);
  Future<void> saveProject(EarningProject project);
  Future<void> saveSettings(ParentSettings settings);
}

/// In-memory demo repository with realistic Indonesian seed data.
class LocalKidsMoneyRepository implements KidsMoneyRepository {
  LocalKidsMoneyRepository() {
    final now = DateTime.now();

    _children = [
      const ChildProfile(id: 'c_001', name: 'Raka', age: '8-10', avatar: 'cat'),
      const ChildProfile(id: 'c_002', name: 'Alya', age: '5-7', avatar: 'duck'),
      const ChildProfile(id: 'c_003', name: 'Dimas', age: '11-12', avatar: 'fox'),
    ];

    _balances = {
      'c_001': const WalletBalance(spend: 50000, save: 150000, share: 50000),
      'c_002': const WalletBalance(spend: 70000, save: 120000, share: 30000),
      'c_003': const WalletBalance(spend: 35000, save: 210000, share: 45000),
    };

    _goals = [
      SavingsGoal(
        id: 'g_001',
        childId: 'c_001',
        title: 'Sepeda Baru Polygon',
        current: 450000,
        target: 1000000,
        icon: '🚲',
        createdAt: now.subtract(const Duration(days: 20)),
      ),
      SavingsGoal(
        id: 'g_002',
        childId: 'c_001',
        title: 'Buku Komik Sains',
        current: 45000,
        target: 75000,
        icon: '📚',
        createdAt: now.subtract(const Duration(days: 7)),
      ),
      SavingsGoal(
        id: 'g_003',
        childId: 'c_002',
        title: 'Boneka Kelinci',
        current: 120000,
        target: 200000,
        icon: '🐰',
        createdAt: now.subtract(const Duration(days: 14)),
      ),
      SavingsGoal(
        id: 'g_004',
        childId: 'c_003',
        title: 'Headset Belajar',
        current: 210000,
        target: 350000,
        icon: '🎧',
        createdAt: now.subtract(const Duration(days: 18)),
      ),
    ];

    _transactions = [
      MoneyTransaction(
        id: 'tx_001',
        childId: 'c_001',
        description: 'Uang saku mingguan (bagi otomatis)',
        amount: 50000,
        type: TransactionType.income,
        wallet: WalletType.save,
        createdAt: now.subtract(const Duration(hours: 3)),
        note: 'Masuk ke Jajan, Tabungan, dan Berbagi',
      ),
      MoneyTransaction(
        id: 'tx_002',
        childId: 'c_001',
        description: 'Beli es krim cokelat',
        amount: 12000,
        type: TransactionType.expense,
        wallet: WalletType.spend,
        createdAt: now.subtract(const Duration(days: 1, hours: 2)),
      ),
      MoneyTransaction(
        id: 'tx_003',
        childId: 'c_001',
        description: 'Hadiah misi: Merapikan kamar',
        amount: 15000,
        type: TransactionType.income,
        wallet: WalletType.save,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      MoneyTransaction(
        id: 'tx_004',
        childId: 'c_001',
        description: 'Sedekah kotak masjid',
        amount: 10000,
        type: TransactionType.expense,
        wallet: WalletType.share,
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      MoneyTransaction(
        id: 'tx_005',
        childId: 'c_002',
        description: 'Uang saku mingguan',
        amount: 40000,
        type: TransactionType.income,
        wallet: WalletType.spend,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      MoneyTransaction(
        id: 'tx_006',
        childId: 'c_002',
        description: 'Menabung dari hadiah ulang tahun',
        amount: 50000,
        type: TransactionType.income,
        wallet: WalletType.save,
        createdAt: now.subtract(const Duration(days: 4)),
      ),
      MoneyTransaction(
        id: 'tx_007',
        childId: 'c_003',
        description: 'Bonus bantu cuci mobil',
        amount: 25000,
        type: TransactionType.income,
        wallet: WalletType.save,
        createdAt: now.subtract(const Duration(days: 1, hours: 5)),
      ),
    ];

    _tasks = [
      MoneyTask(
        id: 't_001',
        childId: 'c_001',
        title: 'Merapikan meja belajar',
        description: 'Susun buku pelajaran dan bersihkan alat tulis setelah belajar.',
        reward: 15000,
        targetWallet: WalletType.save,
        status: TaskStatus.waitingApproval,
        createdAt: now.subtract(const Duration(days: 1)),
        submittedAt: now.subtract(const Duration(hours: 2)),
      ),
      MoneyTask(
        id: 't_002',
        childId: 'c_001',
        title: 'Membaca buku 20 menit',
        description: 'Baca buku cerita atau pengetahuan sebelum tidur.',
        reward: 10000,
        targetWallet: WalletType.spend,
        status: TaskStatus.active,
        createdAt: now.subtract(const Duration(hours: 10)),
      ),
      MoneyTask(
        id: 't_003',
        childId: 'c_001',
        title: 'Membantu menyiram tanaman',
        description: 'Siram semua pot di teras depan pada pagi hari.',
        reward: 10000,
        targetWallet: WalletType.share,
        status: TaskStatus.completed,
        createdAt: now.subtract(const Duration(days: 4)),
        submittedAt: now.subtract(const Duration(days: 3)),
        reviewedAt: now.subtract(const Duration(days: 3)),
        reviewNote: 'Mantap Raka, tanaman terlihat segar!',
      ),
      MoneyTask(
        id: 't_004',
        childId: 'c_002',
        title: 'Membereskan mainan setelah bermain',
        description: 'Masukkan semua balok dan boneka ke kotak mainan.',
        reward: 10000,
        targetWallet: WalletType.save,
        status: TaskStatus.waitingApproval,
        createdAt: now.subtract(const Duration(days: 1)),
        submittedAt: now.subtract(const Duration(hours: 4)),
      ),
      MoneyTask(
        id: 't_005',
        childId: 'c_003',
        title: 'Membuang sampah terpilah',
        description: 'Pisahkan sampah organik dan plastik sebelum dijemput petugas.',
        reward: 20000,
        targetWallet: WalletType.save,
        status: TaskStatus.active,
        createdAt: now.subtract(const Duration(hours: 8)),
      ),
    ];

    _projects = [
      EarningProject(
        id: 'p_001',
        childId: 'c_001',
        title: 'Jualan Kartu Ucapan Buatan Sendiri',
        description: 'Membuat kartu ucapan gambar tangan untuk dijual ke tante & om.',
        targetEarning: 100000,
        earned: 45000,
        status: EarningProjectStatus.inProgress,
        createdAt: now.subtract(const Duration(days: 10)),
      ),
      EarningProject(
        id: 'p_002',
        childId: 'c_001',
        title: 'Cuci Sepeda & Motor Ayah',
        description: 'Membantu mencuci kendaraan keluarga setiap akhir pekan.',
        targetEarning: 60000,
        earned: 20000,
        status: EarningProjectStatus.inProgress,
        createdAt: now.subtract(const Duration(days: 5)),
      ),
      EarningProject(
        id: 'p_003',
        childId: 'c_002',
        title: 'Membuat Gelang Manik-Manik',
        description: 'Merangkai gelang warna-warni untuk hadiah teman.',
        targetEarning: 50000,
        earned: 0,
        status: EarningProjectStatus.idea,
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      EarningProject(
        id: 'p_004',
        childId: 'c_003',
        title: 'Jualan Es Lilin Buah',
        description: 'Membuat es lilin mangga & stroberi bersama Ibu di akhir pekan.',
        targetEarning: 150000,
        earned: 90000,
        status: EarningProjectStatus.inProgress,
        createdAt: now.subtract(const Duration(days: 12)),
      ),
    ];

    _badges = [
      AchievementBadge(
        id: 'b_001',
        title: 'Penabung Pertama',
        description: 'Berhasil menyisihkan uang ke dompet Tabungan.',
        icon: '🌱',
        unlocked: true,
        unlockedAt: now.subtract(const Duration(days: 15)),
      ),
      AchievementBadge(
        id: 'b_002',
        title: 'Anak Dermawan',
        description: 'Pernah berbagi dari dompet Berbagi.',
        icon: '💝',
        unlocked: true,
        unlockedAt: now.subtract(const Duration(days: 3)),
      ),
      const AchievementBadge(
        id: 'b_003',
        title: 'Rajin Menuntaskan Misi',
        description: 'Selesaikan 5 misi dengan persetujuan orang tua.',
        icon: '🏆',
        unlocked: false,
      ),
      const AchievementBadge(
        id: 'b_004',
        title: 'Pengusaha Cilik',
        description: 'Mulai proyek cari uang pertamamu.',
        icon: '🚀',
        unlocked: true,
      ),
    ];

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
