import 'package:flutter/material.dart';
import '../../../application/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../domain/models/kids_money_models.dart';
import '../widgets/wallet_breakdown_card.dart';

enum _ReportPeriod { week, month }

/// Parent Mode Laporan tab: period selector (Minggu Ini / Bulan Ini),
/// Income vs Expense summary pair, 3-wallet distribution, and plain-Indonesian
/// family financial insight card.
class ParentReportsTab extends StatefulWidget {
  const ParentReportsTab({super.key});

  @override
  State<ParentReportsTab> createState() => _ParentReportsTabState();
}

class _ParentReportsTabState extends State<ParentReportsTab> {
  _ReportPeriod _period = _ReportPeriod.week;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final child = state.selectedChild;
    final balance = state.selectedBalance;
    final now = DateTime.now();
    final days = _period == _ReportPeriod.week ? 7 : 30;
    final cutoff = now.subtract(Duration(days: days));

    var income = 0;
    var expense = 0;
    for (final tx in state.selectedTransactions) {
      if (tx.createdAt.isBefore(cutoff)) continue;
      if (tx.isIncome) income += tx.amount;
      if (tx.isExpense) expense += tx.amount;
    }

    final insightText = _buildInsight(
      childName: child.name,
      balance: balance,
      income: income,
      expense: expense,
      periodLabel: _period == _ReportPeriod.week ? 'minggu ini' : 'bulan ini',
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppColors.brandPrimarySoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              _PeriodPill(
                label: 'Minggu Ini',
                selected: _period == _ReportPeriod.week,
                onTap: () => setState(() => _period = _ReportPeriod.week),
              ),
              _PeriodPill(
                label: 'Bulan Ini',
                selected: _period == _ReportPeriod.month,
                onTap: () => setState(() => _period = _ReportPeriod.month),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Income vs Expense Summary Pair
        Row(
          children: [
            Expanded(
              child: _SummaryMetricCard(
                label: 'Pemasukan',
                amount: income,
                color: AppColors.success,
                bgColor: AppColors.successBg,
                icon: Icons.south_west_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryMetricCard(
                label: 'Pengeluaran',
                amount: expense,
                color: AppColors.danger,
                bgColor: AppColors.dangerBg,
                icon: Icons.north_east_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 3-Wallet Distribution
        WalletBreakdownCard(
          balance: balance,
          title: 'Distribusi 3 Dompet ${child.name}',
          subtitle: 'Saldo dan persentase saat ini',
        ),
        const SizedBox(height: 16),

        // Plain-Indonesian Financial Insight Card
        AppCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.spendBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.lightbulb_outline_rounded,
                  color: AppColors.spendFg,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ringkasan Keluarga',
                      style: AppTextStyles.title.copyWith(
                        color: AppColors.brandPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      insightText,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.parentTextPrimary,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _buildInsight({
    required String childName,
    required WalletBalance balance,
    required int income,
    required int expense,
    required String periodLabel,
  }) {
    final total = balance.total;
    if (total <= 0 && income == 0 && expense == 0) {
      return 'Belum ada aktivitas keuangan $childName $periodLabel. '
          'Yuk mulai dengan menambahkan uang saku atau membuat misi ringan.';
    }

    final savePct = total <= 0 ? 0 : ((balance.save / total) * 100).round();
    final net = income - expense;
    final netText = net >= 0
        ? 'Saldo $childName bertambah bersih ${AppFormat.rupiah(net)} $periodLabel.'
        : 'Pengeluaran $periodLabel lebih besar ${AppFormat.rupiah(net.abs())} dari pemasukan.';

    final saveAdvice = savePct >= 45
        ? 'Porsi Tabungan sudah sangat sehat ($savePct% dari total saldo).'
        : 'Ajak $childName menyisihkan lebih banyak ke dompet Tabungan agar target impiannya cepat tercapai.';

    return '$netText $saveAdvice';
  }
}

class _SummaryMetricCard extends StatelessWidget {
  const _SummaryMetricCard({
    required this.label,
    required this.amount,
    required this.color,
    required this.bgColor,
    required this.icon,
  });

  final String label;
  final int amount;
  final Color color;
  final Color bgColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: bgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 16, color: color),
              ),
              const SizedBox(width: 8),
              Text(label, style: AppTextStyles.caption),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            AppFormat.rupiah(amount),
            style: AppTextStyles.amountLarge.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

class _PeriodPill extends StatelessWidget {
  const _PeriodPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.brandPrimary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.brandPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
