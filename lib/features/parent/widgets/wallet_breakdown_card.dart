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
          ...wallets.map((w) {
            final amount = balance.amountFor(w);
            final pct = total <= 0 ? 0 : ((amount / total) * 100).round();
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: WalletBadge.barColor(w),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      w.label,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.parentTextPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: WalletBadge.bgColor(w),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$pct%',
                      style: AppTextStyles.caption.copyWith(
                        color: WalletBadge.fgColor(w),
                        fontWeight: FontWeight.w700,
                        fontFeatures: AppTextStyles.tabularFigures,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 104,
                    child: Text(
                      AppFormat.rupiah(amount),
                      textAlign: TextAlign.right,
                      style: AppTextStyles.amountSmall.copyWith(
                        color: AppColors.parentTextPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
