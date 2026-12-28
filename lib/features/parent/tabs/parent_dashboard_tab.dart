import 'package:flutter/material.dart';
import '../../../application/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_header.dart';
import '../../../domain/models/kids_money_models.dart';
import '../sheets/add_balance_sheet.dart';
import '../sheets/add_child_sheet.dart';
import '../sheets/create_goal_sheet.dart';
import '../sheets/create_mission_sheet.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/wallet_breakdown_card.dart';

/// Parent Mode Home / Beranda tab: calm overview, pending approvals,
/// hero balance with Anak Ini / Keluarga toggle, 3-wallet breakdown,
/// 2x2 quick actions, and recent transactions.
class ParentDashboardTab extends StatefulWidget {
  const ParentDashboardTab({super.key});

  @override
  State<ParentDashboardTab> createState() => _ParentDashboardTabState();
}

class _ParentDashboardTabState extends State<ParentDashboardTab> {
  bool _showFamilyTotal = false;

  WalletBalance _familyBalance(AppState state) {
    var spend = 0;
    var save = 0;
    var share = 0;
    for (final b in state.balances.values) {
      spend += b.spend;
      save += b.save;
      share += b.share;
    }
    return WalletBalance(spend: spend, save: save, share: share);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    if (state.children.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 28, 16, 28),
        children: [
          EmptyState(
            icon: Icons.child_care_rounded,
            iconColor: AppColors.brandPrimary,
            iconBgColor: AppColors.brandPrimarySoft,
            title: 'Belum Ada Profil Anak',
            subtitle:
                'Tambahkan profil anak pertama Anda untuk mulai membagi uang saku ke 3 dompet pintar.',
            actionLabel: '+ Tambah Anak Pertama',
            onAction: () => showAddChildSheet(context),
          ),
        ],
      );
    }

    final pendingCount = state.totalWaitingApprovalCount;
    final child = state.selectedChild;
    final displayedBalance =
        _showFamilyTotal ? _familyBalance(state) : state.selectedBalance;
    final recentTx = state.selectedTransactions.take(3).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        if (pendingCount > 0) ...[
          AppCard(
            color: AppColors.warningBg,
            borderColor: AppColors.brandAccent.withValues(alpha: 0.35),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.brandAccent.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.task_alt_rounded,
                    color: AppColors.warning,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$pendingCount Misi Menunggu Persetujuan',
                        style: AppTextStyles.title.copyWith(
                          color: AppColors.warning,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Periksa laporan anak dan kirim hadiahnya.',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.parentTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () => state.selectParentTab(2),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.brandAccent,
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  child: const Text('Tinjau'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Hero Balance Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.brandPrimary,
                Color(0xFF0D9488),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _showFamilyTotal
                          ? 'Total Saldo Keluarga'
                          : 'Saldo ${child.name}',
                      style: AppTextStyles.body.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  _ScopeTogglePill(
                    showFamilyTotal: _showFamilyTotal,
                    onChanged: (val) => setState(() => _showFamilyTotal = val),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                AppFormat.rupiah(displayedBalance.total),
                style: AppTextStyles.amountHero.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => showAddBalanceSheet(context),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Tambah Saldo'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.brandPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 3-Wallet Breakdown
        WalletBreakdownCard(
          balance: displayedBalance,
          title: _showFamilyTotal
              ? 'Distribusi Dompet Keluarga'
              : 'Dompet ${child.name}',
          subtitle: 'Jajan • Tabungan • Berbagi',
        ),
        const SizedBox(height: 20),

        // 2x2 Quick Actions
        const SectionHeader(
          title: 'Aksi Cepat',
          subtitle: 'Kelola saldo, misi, dan target anak',
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.75,
          children: [
            _QuickActionCard(
              icon: Icons.account_balance_wallet_rounded,
              iconColor: AppColors.brandPrimary,
              iconBg: AppColors.brandPrimarySoft,
              label: '+ Tambah Saldo',
              onTap: () => showAddBalanceSheet(context),
            ),
            _QuickActionCard(
              icon: Icons.receipt_long_rounded,
              iconColor: AppColors.danger,
              iconBg: AppColors.dangerBg,
              label: 'Catat Pengeluaran',
              onTap: () => showAddBalanceSheet(context, isExpense: true),
            ),
            _QuickActionCard(
              icon: Icons.flag_rounded,
              iconColor: AppColors.brandAccent,
              iconBg: AppColors.brandAccentSoft,
              label: '+ Misi Baru',
              onTap: () => showCreateMissionSheet(context),
            ),
            _QuickActionCard(
              icon: Icons.savings_rounded,
              iconColor: AppColors.shareFg,
              iconBg: AppColors.shareBg,
              label: '+ Target Impian',
              onTap: () => showCreateGoalSheet(context),
            ),
          ],
        ),
        const SizedBox(height: 22),

        // Aktivitas Terbaru
        SectionHeader(
          title: 'Aktivitas Terbaru',
          subtitle: 'Transaksi terakhir ${child.name}',
          actionLabel: 'Lihat Semua',
          onAction: () => state.selectParentTab(1),
        ),
        const SizedBox(height: 10),
        if (recentTx.isEmpty)
          EmptyState(
            icon: Icons.swap_vert_rounded,
            title: 'Belum ada aktivitas',
            subtitle: 'Mulai catat uang saku atau pengeluaran ${child.name}.',
            actionLabel: 'Tambah Saldo',
            onAction: () => showAddBalanceSheet(context),
          )
        else
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              children: [
                for (var i = 0; i < recentTx.length; i++) ...[
                  ParentTransactionTile(transaction: recentTx[i]),
                  if (i < recentTx.length - 1) const Divider(height: 1),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _ScopeTogglePill extends StatelessWidget {
  const _ScopeTogglePill({
    required this.showFamilyTotal,
    required this.onChanged,
  });

  final bool showFamilyTotal;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ScopeOption(
            label: 'Anak Ini',
            selected: !showFamilyTotal,
            onTap: () => onChanged(false),
          ),
          _ScopeOption(
            label: 'Keluarga',
            selected: showFamilyTotal,
            onTap: () => onChanged(true),
          ),
        ],
      ),
    );
  }
}

class _ScopeOption extends StatelessWidget {
  const _ScopeOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.brandPrimary : Colors.white,
          ),
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.title.copyWith(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
