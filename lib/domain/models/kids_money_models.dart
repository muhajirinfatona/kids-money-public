import 'package:flutter/material.dart';

enum UserMode { parent, child }

enum WalletType { spend, save, share }

enum TransactionType { income, expense, transfer }

enum TaskStatus { active, waitingApproval, completed, rejected }

enum EarningProjectStatus { idea, inProgress, completed }

extension WalletTypeX on WalletType {
  String get label => switch (this) {
        WalletType.spend => 'Jajan',
        WalletType.save => 'Tabungan',
        WalletType.share => 'Berbagi',
      };

  String get description => switch (this) {
        WalletType.spend => 'Untuk beli jajanan atau keinginan kecil',
        WalletType.save => 'Disimpan untuk tujuan impian jangka panjang',
        WalletType.share => 'Untuk sedekah, hadiah, dan berbagi ke sesama',
      };

  IconData get icon => switch (this) {
        WalletType.spend => Icons.shopping_bag_rounded,
        WalletType.save => Icons.savings_rounded,
        WalletType.share => Icons.volunteer_activism_rounded,
      };
}

class ChildProfile {
  const ChildProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.avatar,
  });

  final String id;
  final String name;
  final String age;
  final String avatar;

  ChildProfile copyWith({
    String? id,
    String? name,
    String? age,
    String? avatar,
  }) =>
      ChildProfile(
        id: id ?? this.id,
        name: name ?? this.name,
        age: age ?? this.age,
        avatar: avatar ?? this.avatar,
      );

  factory ChildProfile.fromMap(Map<String, dynamic> map) => ChildProfile(
        id: map['id']?.toString() ?? '',
        name: map['name']?.toString() ?? '',
        age: (map['age'] ?? map['age_group'])?.toString() ?? '8-10',
        avatar: map['avatar']?.toString() ?? '🧑🏻',
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'age': age,
        'avatar': avatar,
      };
}

class WalletBalance {
  const WalletBalance({this.spend = 0, this.save = 0, this.share = 0});

  final int spend;
  final int save;
  final int share;

  int get total => spend + save + share;

  int amountFor(WalletType type) => switch (type) {
        WalletType.spend => spend,
        WalletType.save => save,
        WalletType.share => share,
      };

  WalletBalance add(WalletType type, int amount) => switch (type) {
        WalletType.spend => copyWith(spend: spend + amount),
        WalletType.save => copyWith(save: save + amount),
        WalletType.share => copyWith(share: share + amount),
      };

  WalletBalance subtract(WalletType type, int amount) => switch (type) {
        WalletType.spend => copyWith(spend: (spend - amount).clamp(0, spend)),
        WalletType.save => copyWith(save: (save - amount).clamp(0, save)),
        WalletType.share => copyWith(share: (share - amount).clamp(0, share)),
      };

  WalletBalance copyWith({int? spend, int? save, int? share}) => WalletBalance(
        spend: spend ?? this.spend,
        save: save ?? this.save,
        share: share ?? this.share,
      );

  factory WalletBalance.fromMap(Map<String, dynamic> map) => WalletBalance(
        spend: _parseInt(map['spend']),
        save: _parseInt(map['save']),
        share: _parseInt(map['share']),
      );

  Map<String, dynamic> toMap() => {
        'spend': spend,
        'save': save,
        'share': share,
      };
}

class SavingsGoal {
  const SavingsGoal({
    required this.id,
    required this.childId,
    required this.title,
    required this.current,
    required this.target,
    this.icon = '🎯',
    this.createdAt,
  });

  final String id;
  final String childId;
  final String title;
  final int current;
  final int target;
  final String icon;
  final DateTime? createdAt;

  double get progress => target <= 0 ? 0 : (current / target).clamp(0.0, 1.0);
  bool get isCompleted => target > 0 && current >= target;
  int get remaining => target <= current ? 0 : target - current;

  SavingsGoal copyWith({
    String? id,
    String? childId,
    String? title,
    int? current,
    int? target,
    String? icon,
    DateTime? createdAt,
  }) =>
      SavingsGoal(
        id: id ?? this.id,
        childId: childId ?? this.childId,
        title: title ?? this.title,
        current: current ?? this.current,
        target: target ?? this.target,
        icon: icon ?? this.icon,
        createdAt: createdAt ?? this.createdAt,
      );

  factory SavingsGoal.fromMap(Map<String, dynamic> map) => SavingsGoal(
        id: map['id']?.toString() ?? '',
        childId: (map['childId'] ?? map['child_id'])?.toString() ?? '',
        title: map['title']?.toString() ?? '',
        current: _parseInt(map['current'] ?? map['current_amount']),
        target: _parseInt(map['target'] ?? map['target_amount']),
        icon: map['icon']?.toString() ?? '🎯',
        createdAt: _parseDate(map['createdAt'] ?? map['created_at']),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'child_id': childId,
        'title': title,
        'current_amount': current,
        'target_amount': target,
        'icon': icon,
        if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      };
}

class MoneyTransaction {
  const MoneyTransaction({
    required this.id,
    required this.childId,
    required this.description,
    required this.amount,
    required this.type,
    required this.wallet,
    required this.createdAt,
    this.targetWallet,
    this.note,
  });

  final String id;
  final String childId;
  final String description;
  final int amount;
  final TransactionType type;
  final WalletType wallet;
  final WalletType? targetWallet;
  final DateTime createdAt;
  final String? note;

  bool get isIncome => type == TransactionType.income;
  bool get isExpense => type == TransactionType.expense;
  bool get isTransfer => type == TransactionType.transfer;

  MoneyTransaction copyWith({
    String? id,
    String? childId,
    String? description,
    int? amount,
    TransactionType? type,
    WalletType? wallet,
    WalletType? targetWallet,
    DateTime? createdAt,
    String? note,
  }) =>
      MoneyTransaction(
        id: id ?? this.id,
        childId: childId ?? this.childId,
        description: description ?? this.description,
        amount: amount ?? this.amount,
        type: type ?? this.type,
        wallet: wallet ?? this.wallet,
        targetWallet: targetWallet ?? this.targetWallet,
        createdAt: createdAt ?? this.createdAt,
        note: note ?? this.note,
      );

  factory MoneyTransaction.fromMap(Map<String, dynamic> map) => MoneyTransaction(
        id: map['id']?.toString() ?? '',
        childId: (map['childId'] ?? map['child_id'])?.toString() ?? '',
        description: map['description']?.toString() ?? '',
        amount: _parseInt(map['amount']),
        type: _parseEnum(
          TransactionType.values,
          map['type']?.toString(),
          TransactionType.income,
        ),
        wallet: _parseEnum(
          WalletType.values,
          map['wallet']?.toString(),
          WalletType.spend,
        ),
        targetWallet: (map['targetWallet'] ?? map['target_wallet']) != null
            ? _parseEnum(
                WalletType.values,
                (map['targetWallet'] ?? map['target_wallet'])?.toString(),
                WalletType.save,
              )
            : null,
        createdAt: _parseDate(map['createdAt'] ?? map['created_at']) ??
            DateTime.now(),
        note: map['note']?.toString(),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'child_id': childId,
        'description': description,
        'amount': amount,
        'type': type.name,
        'wallet': wallet.name,
        if (targetWallet != null) 'target_wallet': targetWallet!.name,
        'created_at': createdAt.toIso8601String(),
        if (note != null) 'note': note,
      };
}

class MoneyTask {
  const MoneyTask({
    required this.id,
    required this.childId,
    required this.title,
    required this.reward,
    required this.status,
    this.description = '',
    this.targetWallet = WalletType.save,
    this.createdAt,
    this.submittedAt,
    this.reviewedAt,
    this.reviewNote,
  });

  final String id;
  final String childId;
  final String title;
  final String description;
  final int reward;
  final WalletType targetWallet;
  final TaskStatus status;
  final DateTime? createdAt;
  final DateTime? submittedAt;
  final DateTime? reviewedAt;
  final String? reviewNote;

  bool get isCompleted => status == TaskStatus.completed;
  bool get isWaitingApproval => status == TaskStatus.waitingApproval;
  bool get isActive => status == TaskStatus.active;
  bool get isRejected => status == TaskStatus.rejected;

  MoneyTask copyWith({
    String? id,
    String? childId,
    String? title,
    String? description,
    int? reward,
    WalletType? targetWallet,
    TaskStatus? status,
    DateTime? createdAt,
    DateTime? submittedAt,
    DateTime? reviewedAt,
    String? reviewNote,
  }) =>
      MoneyTask(
        id: id ?? this.id,
        childId: childId ?? this.childId,
        title: title ?? this.title,
        description: description ?? this.description,
        reward: reward ?? this.reward,
        targetWallet: targetWallet ?? this.targetWallet,
        status: status ?? this.status,
        createdAt: createdAt ?? this.createdAt,
        submittedAt: submittedAt ?? this.submittedAt,
        reviewedAt: reviewedAt ?? this.reviewedAt,
        reviewNote: reviewNote ?? this.reviewNote,
      );

  factory MoneyTask.fromMap(Map<String, dynamic> map) => MoneyTask(
        id: map['id']?.toString() ?? '',
        childId: (map['childId'] ?? map['child_id'])?.toString() ?? '',
        title: map['title']?.toString() ?? '',
        description: map['description']?.toString() ?? '',
        reward: _parseInt(map['reward']),
        targetWallet: _parseEnum(
          WalletType.values,
          (map['targetWallet'] ?? map['target_wallet'])?.toString(),
          WalletType.save,
        ),
        status: _parseEnum(
          TaskStatus.values,
          map['status']?.toString(),
          TaskStatus.active,
        ),
        createdAt: _parseDate(map['createdAt'] ?? map['created_at']),
        submittedAt: _parseDate(map['submittedAt'] ?? map['submitted_at']),
        reviewedAt: _parseDate(map['reviewedAt'] ?? map['reviewed_at']),
        reviewNote: (map['reviewNote'] ?? map['review_note'])?.toString(),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'child_id': childId,
        'title': title,
        'description': description,
        'reward': reward,
        'target_wallet': targetWallet.name,
        'status': status.name,
        if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
        if (submittedAt != null) 'submitted_at': submittedAt!.toIso8601String(),
        if (reviewedAt != null) 'reviewed_at': reviewedAt!.toIso8601String(),
        if (reviewNote != null) 'review_note': reviewNote,
      };
}

class EarningProject {
  const EarningProject({
    required this.id,
    required this.childId,
    required this.title,
    required this.targetEarning,
    this.description = '',
    this.earned = 0,
    this.status = EarningProjectStatus.idea,
    this.createdAt,
  });

  final String id;
  final String childId;
  final String title;
  final String description;
  final int targetEarning;
  final int earned;
  final EarningProjectStatus status;
  final DateTime? createdAt;

  double get progress =>
      targetEarning <= 0 ? 0 : (earned / targetEarning).clamp(0.0, 1.0);
  bool get isCompleted =>
      status == EarningProjectStatus.completed ||
      (targetEarning > 0 && earned >= targetEarning);
  int get remaining => targetEarning <= earned ? 0 : targetEarning - earned;

  EarningProject copyWith({
    String? id,
    String? childId,
    String? title,
    String? description,
    int? targetEarning,
    int? earned,
    EarningProjectStatus? status,
    DateTime? createdAt,
  }) =>
      EarningProject(
        id: id ?? this.id,
        childId: childId ?? this.childId,
        title: title ?? this.title,
        description: description ?? this.description,
        targetEarning: targetEarning ?? this.targetEarning,
        earned: earned ?? this.earned,
        status: status ?? this.status,
        createdAt: createdAt ?? this.createdAt,
      );

  factory EarningProject.fromMap(Map<String, dynamic> map) => EarningProject(
        id: map['id']?.toString() ?? '',
        childId: (map['childId'] ?? map['child_id'])?.toString() ?? '',
        title: map['title']?.toString() ?? '',
        description: map['description']?.toString() ?? '',
        targetEarning:
            _parseInt(map['targetEarning'] ?? map['target_earning']),
        earned: _parseInt(map['earned']),
        status: _parseEnum(
          EarningProjectStatus.values,
          map['status']?.toString(),
          EarningProjectStatus.idea,
        ),
        createdAt: _parseDate(map['createdAt'] ?? map['created_at']),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'child_id': childId,
        'title': title,
        'description': description,
        'target_earning': targetEarning,
        'earned': earned,
        'status': status.name,
        if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      };
}

class AchievementBadge {
  const AchievementBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    this.unlocked = false,
    this.unlockedAt,
  });

  final String id;
  final String title;
  final String description;
  final String icon;
  final bool unlocked;
  final DateTime? unlockedAt;

  AchievementBadge copyWith({
    String? id,
    String? title,
    String? description,
    String? icon,
    bool? unlocked,
    DateTime? unlockedAt,
  }) =>
      AchievementBadge(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description ?? this.description,
        icon: icon ?? this.icon,
        unlocked: unlocked ?? this.unlocked,
        unlockedAt: unlockedAt ?? this.unlockedAt,
      );

  factory AchievementBadge.fromMap(Map<String, dynamic> map) => AchievementBadge(
        id: map['id']?.toString() ?? '',
        title: map['title']?.toString() ?? '',
        description: map['description']?.toString() ?? '',
        icon: map['icon']?.toString() ?? '🏅',
        unlocked: map['unlocked'] == true,
        unlockedAt: _parseDate(map['unlockedAt'] ?? map['unlocked_at']),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'icon': icon,
        'unlocked': unlocked,
        if (unlockedAt != null) 'unlocked_at': unlockedAt!.toIso8601String(),
      };
}

class ParentSettings {
  const ParentSettings({
    this.pin = '1234',
    this.autoSplitIncome = true,
    this.spendRatio = 30,
    this.saveRatio = 50,
    this.shareRatio = 20,
    this.requireApprovalForSpend = false,
    this.weeklyAllowanceReminder = true,
  });

  final String pin;
  final bool autoSplitIncome;
  final int spendRatio;
  final int saveRatio;
  final int shareRatio;
  final bool requireApprovalForSpend;
  final bool weeklyAllowanceReminder;

  int get totalRatio => spendRatio + saveRatio + shareRatio;

  ParentSettings copyWith({
    String? pin,
    bool? autoSplitIncome,
    int? spendRatio,
    int? saveRatio,
    int? shareRatio,
    bool? requireApprovalForSpend,
    bool? weeklyAllowanceReminder,
  }) =>
      ParentSettings(
        pin: pin ?? this.pin,
        autoSplitIncome: autoSplitIncome ?? this.autoSplitIncome,
        spendRatio: spendRatio ?? this.spendRatio,
        saveRatio: saveRatio ?? this.saveRatio,
        shareRatio: shareRatio ?? this.shareRatio,
        requireApprovalForSpend:
            requireApprovalForSpend ?? this.requireApprovalForSpend,
        weeklyAllowanceReminder:
            weeklyAllowanceReminder ?? this.weeklyAllowanceReminder,
      );

  factory ParentSettings.fromMap(Map<String, dynamic> map) => ParentSettings(
        pin: map['pin']?.toString() ?? '1234',
        autoSplitIncome: map['autoSplitIncome'] ?? map['auto_split_income'] ?? true,
        spendRatio: _parseInt(map['spendRatio'] ?? map['spend_ratio'], fallback: 30),
        saveRatio: _parseInt(map['saveRatio'] ?? map['save_ratio'], fallback: 50),
        shareRatio: _parseInt(map['shareRatio'] ?? map['share_ratio'], fallback: 20),
        requireApprovalForSpend: map['requireApprovalForSpend'] ??
            map['require_approval_for_spend'] ??
            false,
        weeklyAllowanceReminder: map['weeklyAllowanceReminder'] ??
            map['weekly_allowance_reminder'] ??
            true,
      );

  Map<String, dynamic> toMap() => {
        'pin': pin,
        'auto_split_income': autoSplitIncome,
        'spend_ratio': spendRatio,
        'save_ratio': saveRatio,
        'share_ratio': shareRatio,
        'require_approval_for_spend': requireApprovalForSpend,
        'weekly_allowance_reminder': weeklyAllowanceReminder,
      };
}

/// Result of evaluating a child's purchase decision.
class PurchaseEvaluation {
  const PurchaseEvaluation({
    required this.canAfford,
    required this.remainingAfter,
    required this.message,
    required this.isBigPurchase,
    required this.needsThinking,
  });

  final bool canAfford;
  final int remainingAfter;
  final String message;
  final bool isBigPurchase;
  final bool needsThinking;
}

int _parseInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

DateTime? _parseDate(dynamic value) {
  if (value is DateTime) return value;
  if (value is String && value.isNotEmpty) return DateTime.tryParse(value);
  return null;
}

T _parseEnum<T extends Enum>(List<T> values, String? raw, T fallback) {
  if (raw == null) return fallback;
  for (final v in values) {
    if (v.name == raw) return v;
  }
  return fallback;
}
