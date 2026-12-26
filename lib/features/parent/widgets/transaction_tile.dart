import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/wallet_badge.dart';
import '../../../domain/models/kids_money_models.dart';

/// Shared transaction row with leading semantic icon, wallet badge, time,
/// and signed tabular Rupiah amount.
class ParentTransactionTile extends StatelessWidget {
  const ParentTransactionTile({
    super.key,
    required this.transaction,
    this.childName,
  });

  final MoneyTransaction transaction;
  final String? childName;

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.isIncome;
    final isTransfer = transaction.isTransfer;

    final Color iconBg;
    final Color iconFg;
    final IconData iconData;

    if (isTransfer) {
      iconBg = AppColors.saveBg;
      iconFg = AppColors.saveFg;
      iconData = Icons.swap_horiz_rounded;
    } else if (isIncome) {
      iconBg = AppColors.successBg;
      iconFg = AppColors.success;
      iconData = Icons.south_west_rounded;
    } else {
      iconBg = AppColors.dangerBg;
      iconFg = AppColors.danger;
      iconData = Icons.north_east_rounded;
    }

    final amountText = isTransfer
        ? AppFormat.rupiah(transaction.amount)
        : AppFormat.signedRupiah(transaction.amount, isIncome);

    final amountColor = isTransfer
        ? AppColors.parentTextPrimary
        : (isIncome ? AppColors.success : AppColors.danger);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(iconData, size: 20, color: iconFg),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.title.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    WalletBadge(wallet: transaction.wallet, compact: true),
                    if (childName != null)
                      Text(
                        childName!,
                        style: AppTextStyles.caption,
                      ),
                    Text(
                      AppFormat.timeLabel(transaction.createdAt),
                      style: AppTextStyles.caption.copyWith(
                        fontFeatures: AppTextStyles.tabularFigures,
                      ),
                    ),
                  ],
                ),
                if (transaction.note != null &&
                    transaction.note!.trim().isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    transaction.note!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            amountText,
            style: AppTextStyles.amountSmall.copyWith(color: amountColor),
          ),
        ],
      ),
    );
  }
}
