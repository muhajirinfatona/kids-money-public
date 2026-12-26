import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/wallet_badge.dart';
import '../../../domain/models/kids_money_models.dart';

/// Shared 3-wallet breakdown card with horizontal stacked proportional bar,
/// percentages, and Rupiah amounts in tabular figures.
class WalletBreakdownCard extends StatelessWidget {
  const WalletBreakdownCard({
    super.key,
    required this.balance,
    this.title = 'Pembagian 3 Dompet',
    this.subtitle,
  });

  final WalletBalance balance;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final total = balance.total;
    final wallets = WalletType.values;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.title),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(subtitle!, style: AppTextStyles.caption),
                    ],
                  ],
                ),
              ),
              Text(
                AppFormat.rupiah(total),
                style: AppTextStyles.amountMedium.copyWith(
                  color: AppColors.parentTextPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 12,
              child: total <= 0
                  ? Container(color: AppColors.parentSurfaceSubtle)
                  : Row(
                      children: wallets.map((w) {
                        final amount = balance.amountFor(w);
                        if (amount <= 0) return const SizedBox.shrink();
                        return Flexible(
                          flex: amount,
                          child: Container(color: WalletBadge.barColor(w)),
                        );
                      }).toList(),
                    ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (var i = 0; i < wallets.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _WalletMatrixCell(
                    wallet: wallets[i],
                    amount: balance.amountFor(wallets[i]),
                    pct: total <= 0
                        ? 0
                        : ((balance.amountFor(wallets[i]) / total) * 100)
                            .round(),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _WalletMatrixCell extends StatelessWidget {
  const _WalletMatrixCell({
    required this.wallet,
    required this.amount,
    required this.pct,
  });

  final WalletType wallet;
  final int amount;
  final int pct;

  @override
  Widget build(BuildContext context) {
    final bg = WalletBadge.bgColor(wallet);
    final fg = WalletBadge.fgColor(wallet);
    final bar = WalletBadge.barColor(wallet);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: bg.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: WalletBadge.borderColor(wallet)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: bar,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  wallet.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            AppFormat.compactRupiah(amount),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.amountSmall.copyWith(
              color: AppColors.parentTextPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$pct%',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: fg,
              fontFeatures: AppTextStyles.tabularFigures,
            ),
          ),
        ],
      ),
    );
  }
}
