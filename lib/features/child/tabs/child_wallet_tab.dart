import 'package:flutter/material.dart';
import '../../../application/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/wallet_badge.dart';
import '../../../domain/models/kids_money_models.dart';
import '../sheets/can_i_buy_sheet.dart';
import '../sheets/child_expense_sheet.dart';
import '../sheets/child_goal_deposit_sheet.dart';
import '../sheets/child_income_sheet.dart';

/// Child Mode Tab 0: 3-Wallet overview, primary goal, quick actions, and badges.
class ChildWalletTab extends StatelessWidget {
  const ChildWalletTab({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final balance = state.selectedBalance;
    final primaryGoal = state.selectedGoal;
    final badges = state.badges;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        const SectionHeader(
          title: '3 Dompetku',
          subtitle: 'Ketuk dompet untuk lihat kegunaan & catatan terakhir',
        ),
        const SizedBox(height: 12),
        Column(
          children: WalletType.values.map((wallet) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _WalletCard(
                wallet: wallet,
                amount: balance.amountFor(wallet),
                onTap: () => _showWalletDetailSheet(context, wallet),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 10),
        if (primaryGoal != null) ...[
          _PrimaryGoalCard(
            goal: primaryGoal,
            onFund: () => showChildGoalDepositSheet(
              context,
              state,
              initialGoal: primaryGoal,
            ),
            onViewAll: () => state.selectChildTab(1),
          ),
          const SizedBox(height: 20),
        ] else ...[
          _NoGoalPromptCard(onTap: () => state.selectChildTab(1)),
          const SizedBox(height: 20),
        ],
        const SectionHeader(
          title: 'Aksi Cepat',
          subtitle: 'Catat uangmu dengan mudah',
        ),
        const SizedBox(height: 12),
        _QuickActionsGrid(state: state),
        const SizedBox(height: 22),
        const SectionHeader(
          title: 'Prestasi & Lencana',
          subtitle: 'Kumpulkan semua lencana hebat!',
        ),
        const SizedBox(height: 12),
        if (badges.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.childCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.parentBorder),
            ),
            child: const Text(
              'Terus menabung dan selesaikan misi untuk membuka lencana pertamamu!',
              style: AppTextStyles.body,
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: badges.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.45,
            ),
            itemBuilder: (context, index) => _BadgeCard(badge: badges[index]),
          ),
      ],
    );
  }

  void _showWalletDetailSheet(BuildContext context, WalletType wallet) {
    final amount = state.selectedBalance.amountFor(wallet);
    final recentTx = state.selectedTransactions
        .where((tx) => tx.wallet == wallet || tx.targetWallet == wallet)
        .take(3)
        .toList();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
          child: SingleChildScrollView(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.parentBorder,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: WalletBadge.bgColor(wallet),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: WalletBadge.borderColor(wallet),
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.75),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              wallet.icon,
                              size: 26,
                              color: WalletBadge.fgColor(wallet),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Dompet ${wallet.label}',
                                  style: AppTextStyles.headingMedium.copyWith(
                                    color: WalletBadge.fgColor(wallet),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  AppFormat.rupiah(amount),
                                  style: AppTextStyles.amountLarge.copyWith(
                                    color: AppColors.childTextPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Untuk apa dompet ini?',
                      style: AppTextStyles.title,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      wallet.description,
                      style: AppTextStyles.body,
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      '3 Transaksi Terakhir',
                      style: AppTextStyles.title,
                    ),
                    const SizedBox(height: 8),
                    if (recentTx.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.parentSurfaceSubtle,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Belum ada catatan transaksi di dompet ini.',
                          style: AppTextStyles.caption,
                        ),
                      )
                    else
                      ...recentTx.map((tx) {
                        final isPositive = tx.isIncome ||
                            (tx.isTransfer && tx.targetWallet == wallet);
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.parentSurfaceSubtle,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isPositive
                                    ? Icons.arrow_downward_rounded
                                    : Icons.arrow_upward_rounded,
                                size: 18,
                                color: isPositive
                                    ? AppColors.success
                                    : AppColors.spendFg,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tx.description,
                                      style: AppTextStyles.title.copyWith(
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      AppFormat.dateLabel(tx.createdAt),
                                      style: AppTextStyles.caption,
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                AppFormat.signedRupiah(tx.amount, isPositive),
                                style: AppTextStyles.amountSmall.copyWith(
                                  color: isPositive
                                      ? AppColors.success
                                      : AppColors.spendFg,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text('Mengerti!'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WalletCard extends StatelessWidget {
  const _WalletCard({
    required this.wallet,
    required this.amount,
    required this.onTap,
  });

  final WalletType wallet;
  final int amount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = WalletBadge.bgColor(wallet);
    final border = WalletBadge.borderColor(wallet);
    final fg = WalletBadge.fgColor(wallet);

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: 2),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(wallet.icon, color: fg, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      wallet.label,
                      style: AppTextStyles.title.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      wallet.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.childTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    AppFormat.rupiah(amount),
                    style: AppTextStyles.amountMedium.copyWith(
                      color: AppColors.childTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Detail',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: fg,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 14,
                        color: fg,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrimaryGoalCard extends StatelessWidget {
  const _PrimaryGoalCard({
    required this.goal,
    required this.onFund,
    required this.onViewAll,
  });

  final SavingsGoal goal;
  final VoidCallback onFund;
  final VoidCallback onViewAll;

  static IconData _goalIconFor(SavingsGoal goal) {
    final lower = goal.title.toLowerCase();
    if (lower.contains('sepeda') || goal.icon == '🚲') {
      return Icons.directions_bike_rounded;
    }
    if (lower.contains('boneka') ||
        lower.contains('mainan') ||
        goal.icon == '🧸' ||
        goal.icon == '🎮') {
      return Icons.toys_rounded;
    }
    if (lower.contains('buku') || goal.icon == '📚') {
      return Icons.menu_book_rounded;
    }
    if (lower.contains('hadiah') || goal.icon == '🎁') {
      return Icons.card_giftcard_rounded;
    }
    return Icons.flag_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final pct = (goal.progress * 100).round();
    final encouragingText = goal.isCompleted
        ? 'Target impianmu sudah tercapai'
        : 'Tinggal ${AppFormat.rupiah(goal.remaining)} lagi untuk mencapai target';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFCD34D), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Icon(
                    _goalIconFor(goal),
                    color: AppColors.brandAccent,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TARGET IMPIAN UTAMA',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: AppColors.brandAccent,
                      ),
                    ),
                    Text(
                      goal.title,
                      style: AppTextStyles.headingMedium.copyWith(
                        color: AppColors.childTextPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onViewAll,
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: const Text('Semua'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${AppFormat.rupiah(goal.current)} / ${AppFormat.rupiah(goal.target)}',
                style: AppTextStyles.amountSmall.copyWith(
                  color: AppColors.childTextPrimary,
                ),
              ),
              Text(
                '$pct%',
                style: AppTextStyles.amountSmall.copyWith(
                  color: AppColors.brandAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: goal.progress,
              minHeight: 10,
              backgroundColor: const Color(0xFFFEF3C7),
              color: goal.isCompleted
                  ? AppColors.success
                  : AppColors.brandAccent,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            encouragingText,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.warning,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (!goal.isCompleted) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onFund,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.brandAccent,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.savings_rounded),
                label: const Text('Isi Tabungan Impian'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NoGoalPromptCard extends StatelessWidget {
  const _NoGoalPromptCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFCD34D), width: 2),
      ),
      child: Row(
        children: [
          const Text('🎯', style: TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Belum Ada Target Impian', style: AppTextStyles.title),
                Text(
                  'Yuk buat target impian bersama Orang Tua!',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          TextButton(onPressed: onTap, child: const Text('Lihat')),
        ],
      ),
    );
  }
}

class _QuickActionsGrid extends StatelessWidget {
  const _QuickActionsGrid({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final actions = [
      (
        label: 'Aku Dapat\nUang',
        icon: Icons.add_circle_rounded,
        bg: AppColors.successBg,
        fg: AppColors.success,
        onTap: () => showChildIncomeSheet(context, state),
      ),
      (
        label: 'Aku Beli\nSesuatu',
        icon: Icons.shopping_bag_rounded,
        bg: AppColors.spendBg,
        fg: AppColors.spendFg,
        onTap: () => showChildExpenseSheet(context, state),
      ),
      (
        label: 'Misi\nPenghasilan',
        icon: Icons.bolt_rounded,
        bg: AppColors.saveBg,
        fg: AppColors.saveFg,
        onTap: () => state.selectChildTab(2),
      ),
      (
        label: 'Boleh\nBeli?',
        icon: Icons.psychology_alt_rounded,
        bg: AppColors.brandAccentSoft,
        fg: AppColors.brandAccent,
        onTap: () => showCanIBuySheet(context, state),
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: actions.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.9,
      ),
      itemBuilder: (context, index) {
        final item = actions[index];
        return Material(
          color: AppColors.childCard,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: item.onTap,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              constraints: const BoxConstraints(minHeight: 64),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.parentBorder),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: item.bg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(item.icon, color: item.fg, size: 22),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item.label,
                      style: AppTextStyles.title.copyWith(
                        fontSize: 13,
                        height: 1.2,
                        color: AppColors.childTextPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BadgeCard extends StatelessWidget {
  const _BadgeCard({required this.badge});

  final AchievementBadge badge;

  @override
  Widget build(BuildContext context) {
    final unlocked = badge.unlocked;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: unlocked ? const Color(0xFFF0FDF4) : AppColors.parentSurfaceSubtle,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: unlocked
              ? AppColors.brandPrimaryBright.withValues(alpha: 0.45)
              : AppColors.parentBorder,
          width: unlocked ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Opacity(
                opacity: unlocked ? 1 : 0.45,
                child: Text(badge.icon, style: const TextStyle(fontSize: 22)),
              ),
              const Spacer(),
              Icon(
                unlocked ? Icons.verified_rounded : Icons.lock_outline_rounded,
                size: 16,
                color: unlocked ? AppColors.success : AppColors.parentTextMuted,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            badge.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.title.copyWith(
              fontSize: 13,
              color: unlocked
                  ? AppColors.childTextPrimary
                  : AppColors.parentTextMuted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            badge.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }
}
