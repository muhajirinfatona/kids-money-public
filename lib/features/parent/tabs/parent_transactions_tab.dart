import 'package:flutter/material.dart';
import '../../../application/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/wallet_badge.dart';
import '../../../domain/models/kids_money_models.dart';
import '../sheets/add_balance_sheet.dart';
import '../sheets/parent_settings_sheet.dart';
import '../widgets/transaction_tile.dart';

enum _TxTypeFilter { all, income, expense }

/// Parent Mode Mutasi tab: filters by Type & Wallet, grouped by date label.
class ParentTransactionsTab extends StatefulWidget {
  const ParentTransactionsTab({super.key});

  @override
  State<ParentTransactionsTab> createState() => _ParentTransactionsTabState();
}

class _ParentTransactionsTabState extends State<ParentTransactionsTab> {
  _TxTypeFilter _typeFilter = _TxTypeFilter.all;
  WalletType? _walletFilter;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final child = state.selectedChild;
    final settings = state.settings;

    final filtered = state.selectedTransactions.where((tx) {
      if (_typeFilter == _TxTypeFilter.income && !tx.isIncome) return false;
      if (_typeFilter == _TxTypeFilter.expense && !tx.isExpense) return false;
      if (_walletFilter != null && tx.wallet != _walletFilter) return false;
      return true;
    }).toList();

    // Group transactions by formatted date label while preserving order.
    final grouped = <String, List<MoneyTransaction>>{};
    for (final tx in filtered) {
      final label = AppFormat.dateLabel(tx.createdAt);
      grouped.putIfAbsent(label, () => []).add(tx);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        Text('Filter Tipe', style: AppTextStyles.caption),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _FilterChipItem(
              label: 'Semua',
              selected: _typeFilter == _TxTypeFilter.all,
              onTap: () => setState(() => _typeFilter = _TxTypeFilter.all),
            ),
            _FilterChipItem(
              label: 'Masuk',
              selected: _typeFilter == _TxTypeFilter.income,
              activeBg: AppColors.shareBg,
              activeFg: AppColors.shareFg,
              dotColor: AppColors.shareBar,
              onTap: () => setState(() => _typeFilter = _TxTypeFilter.income),
            ),
            _FilterChipItem(
              label: 'Keluar',
              selected: _typeFilter == _TxTypeFilter.expense,
              activeBg: AppColors.spendBg,
              activeFg: AppColors.spendFg,
              dotColor: AppColors.spendBar,
              onTap: () => setState(() => _typeFilter = _TxTypeFilter.expense),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text('Filter Dompet', style: AppTextStyles.caption),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChipItem(
                  label: 'Semua',
                  selected: _walletFilter == null,
                  onTap: () => setState(() => _walletFilter = null),
                ),
                for (final wallet in WalletType.values) ...[
                  const SizedBox(width: 6),
                  _FilterChipItem(
                    label: wallet.label,
                    selected: _walletFilter == wallet,
                    activeBg: WalletBadge.bgColor(wallet),
                    activeFg: WalletBadge.fgColor(wallet),
                    dotColor: WalletBadge.barColor(wallet),
                    onTap: () => setState(() => _walletFilter = wallet),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (filtered.isEmpty)
          EmptyState(
            icon: Icons.receipt_long_rounded,
            iconColor: _typeFilter == _TxTypeFilter.expense ||
                    _walletFilter == WalletType.spend
                ? AppColors.spendFg
                : AppColors.shareFg,
            iconBgColor: _typeFilter == _TxTypeFilter.expense ||
                    _walletFilter == WalletType.spend
                ? AppColors.spendBg
                : AppColors.shareBg,
            title: 'Belum ada mutasi',
            subtitle:
                'Belum ada transaksi ${child.name} yang cocok dengan filter ini.',
            actionLabel: 'Catat Transaksi Pertama',
            onAction: () => showAddBalanceSheet(context),
          )
        else
          ...grouped.entries.map((entry) {
            final txs = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 8),
                    child: Text(
                      entry.key,
                      style: AppTextStyles.title.copyWith(
                        fontSize: 13,
                        color: AppColors.parentTextSecondary,
                      ),
                    ),
                  ),
                  AppCard(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: Column(
                      children: [
                        for (var i = 0; i < txs.length; i++) ...[
                          ParentTransactionTile(transaction: txs[i]),
                          if (i < txs.length - 1) const Divider(height: 1),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        if (filtered.isEmpty) const SizedBox(height: 16),
        AppCard(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Aturan',
                    style: AppTextStyles.title,
                  ),
                  TextButton(
                    onPressed: () => showParentSettingsSheet(context),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(44, 32),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'Ubah rasio',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Divider(height: 1),
              _CompactRuleRow(
                icon: Icons.pie_chart_outline_rounded,
                iconBg: AppColors.brandPrimarySoft,
                iconColor: AppColors.brandPrimary,
                title: 'Bagi Otomatis',
                subtitle:
                    '${settings.spendRatio}% • ${settings.saveRatio}% • ${settings.shareRatio}%',
                value: settings.autoSplitIncome,
                onChanged: (val) => state.updateSettings(autoSplitIncome: val),
              ),
              const Divider(height: 1),
              _CompactRuleRow(
                icon: Icons.verified_user_outlined,
                iconBg: AppColors.spendBg,
                iconColor: AppColors.spendFg,
                title: 'Izin Belanja Anak',
                value: settings.requireApprovalForSpend,
                onChanged: (val) =>
                    state.updateSettings(requireApprovalForSpend: val),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onTap,
    this.activeBg = AppColors.brandPrimarySoft,
    this.activeFg = AppColors.brandPrimary,
    this.dotColor,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color activeBg;
  final Color activeFg;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      showCheckmark: false,
      labelPadding: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dotColor != null) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
          ],
          Text(label),
        ],
      ),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: activeBg,
      side: BorderSide(
        color: selected ? activeFg : AppColors.parentBorder,
      ),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: selected ? activeFg : AppColors.parentTextSecondary,
      ),
    );
  }
}

class _CompactRuleRow extends StatelessWidget {
  const _CompactRuleRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 17, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(fontSize: 11),
                  ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
