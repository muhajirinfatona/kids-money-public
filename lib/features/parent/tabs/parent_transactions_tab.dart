import 'package:flutter/material.dart';
import '../../../application/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../domain/models/kids_money_models.dart';
import '../sheets/add_balance_sheet.dart';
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
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _FilterChipItem(
                label: 'Semua',
                selected: _typeFilter == _TxTypeFilter.all,
                onTap: () => setState(() => _typeFilter = _TxTypeFilter.all),
              ),
              const SizedBox(width: 8),
              _FilterChipItem(
                label: 'Masuk',
                selected: _typeFilter == _TxTypeFilter.income,
                onTap: () => setState(() => _typeFilter = _TxTypeFilter.income),
              ),
              const SizedBox(width: 8),
              _FilterChipItem(
                label: 'Keluar',
                selected: _typeFilter == _TxTypeFilter.expense,
                onTap: () => setState(() => _typeFilter = _TxTypeFilter.expense),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text('Filter Dompet', style: AppTextStyles.caption),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _FilterChipItem(
                label: 'Semua Dompet',
                selected: _walletFilter == null,
                onTap: () => setState(() => _walletFilter = null),
              ),
              for (final wallet in WalletType.values) ...[
                const SizedBox(width: 8),
                _FilterChipItem(
                  label: wallet.label,
                  selected: _walletFilter == wallet,
                  onTap: () => setState(() => _walletFilter = wallet),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (filtered.isEmpty)
          EmptyState(
            icon: Icons.receipt_long_rounded,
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
      ],
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.brandPrimarySoft,
      side: BorderSide(
        color: selected ? AppColors.brandPrimary : AppColors.parentBorder,
      ),
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color:
            selected ? AppColors.brandPrimary : AppColors.parentTextSecondary,
      ),
    );
  }
}
