import 'package:flutter/material.dart';
import '../../domain/models/kids_money_models.dart';
import '../theme/app_theme.dart';

/// Semantic pill/chip displaying a wallet name and color.
class WalletBadge extends StatelessWidget {
  const WalletBadge({
    super.key,
    required this.wallet,
    this.showIcon = true,
    this.compact = false,
  });

  final WalletType wallet;
  final bool showIcon;
  final bool compact;

  static Color bgColor(WalletType wallet) => switch (wallet) {
        WalletType.spend => AppColors.spendBg,
        WalletType.save => AppColors.saveBg,
        WalletType.share => AppColors.shareBg,
      };

  static Color borderColor(WalletType wallet) => switch (wallet) {
        WalletType.spend => AppColors.spendBorder,
        WalletType.save => AppColors.saveBorder,
        WalletType.share => AppColors.shareBorder,
      };

  static Color fgColor(WalletType wallet) => switch (wallet) {
        WalletType.spend => AppColors.spendFg,
        WalletType.save => AppColors.saveFg,
        WalletType.share => AppColors.shareFg,
      };

  static Color barColor(WalletType wallet) => switch (wallet) {
        WalletType.spend => AppColors.spendBar,
        WalletType.save => AppColors.saveBar,
        WalletType.share => AppColors.shareBar,
      };

  @override
  Widget build(BuildContext context) {
    final bg = bgColor(wallet);
    final border = borderColor(wallet);
    final fg = fgColor(wallet);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon) ...[
            Icon(wallet.icon, size: compact ? 13 : 15, color: fg),
            SizedBox(width: compact ? 4 : 5),
          ],
          Text(
            wallet.label,
            style: TextStyle(
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
