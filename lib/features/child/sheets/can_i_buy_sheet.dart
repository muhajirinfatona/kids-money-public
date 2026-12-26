import 'package:flutter/material.dart';
import '../../../application/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/currency_input.dart';
import '../../../core/widgets/wallet_badge.dart';
import '../../../domain/models/kids_money_models.dart';

/// Shows a quick "Boleh Beli?" evaluation sheet powered by [AppState.evaluatePurchase].
Future<void> showCanIBuySheet(BuildContext context, AppState state) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => _CanIBuySheet(state: state),
  );
}

class _CanIBuySheet extends StatefulWidget {
  const _CanIBuySheet({required this.state});

  final AppState state;

  @override
  State<_CanIBuySheet> createState() => _CanIBuySheetState();
}

class _CanIBuySheetState extends State<_CanIBuySheet> {
  final _itemController = TextEditingController();
  final _priceController = TextEditingController();

  WalletType _selectedWallet = WalletType.spend;
  PurchaseEvaluation? _evaluation;

  @override
  void dispose() {
    _itemController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _evaluate() {
    final price = CurrencyInput.parseAmount(_priceController.text);
    final itemName = _itemController.text.trim().isEmpty
        ? 'barang ini'
        : _itemController.text.trim();
    if (price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan harganya dulu ya!')),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _evaluation = widget.state.evaluatePurchase(
        price: price,
        itemName: itemName,
        wallet: _selectedWallet,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final balance = widget.state.selectedBalance;
    final eval = _evaluation;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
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
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.brandAccentSoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.psychology_alt_rounded,
                        color: AppColors.brandAccent,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Boleh Beli?',
                            style: AppTextStyles.headingMedium,
                          ),
                          Text(
                            'Yuk cek dulu apakah uangmu cukup & bijak dibeli',
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _itemController,
                  decoration: const InputDecoration(
                    labelText: 'Mau beli apa?',
                    hintText: 'Contoh: Buku cerita / Mainan',
                  ),
                ),
                const SizedBox(height: 14),
                CurrencyInput(
                  controller: _priceController,
                  label: 'Harganya berapa?',
                  hintText: 'Contoh: 25000',
                  presets: const [10000, 25000, 50000, 100000],
                ),
                const SizedBox(height: 14),
                const Text('Cek pakai dompet:', style: AppTextStyles.title),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: WalletType.values.map((wallet) {
                    final isSelected = _selectedWallet == wallet;
                    final walletBal = balance.amountFor(wallet);
                    return ChoiceChip(
                      label: Text(
                        '${wallet.label} (${AppFormat.compactRupiah(walletBal)})',
                      ),
                      selected: isSelected,
                      selectedColor: WalletBadge.bgColor(wallet),
                      onSelected: (_) =>
                          setState(() => _selectedWallet = wallet),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _evaluate,
                    icon: const Icon(Icons.calculate_rounded),
                    label: const Text('Cek Sekarang'),
                  ),
                ),
                if (eval != null) ...[
                  const SizedBox(height: 16),
                  _EvaluationResultCard(evaluation: eval),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EvaluationResultCard extends StatelessWidget {
  const _EvaluationResultCard({required this.evaluation});

  final PurchaseEvaluation evaluation;

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color border;
    final Color fg;
    final IconData icon;
    final String title;

    if (!evaluation.canAfford) {
      bg = AppColors.dangerBg;
      border = AppColors.danger.withValues(alpha: 0.4);
      fg = AppColors.danger;
      icon = Icons.pause_circle_rounded;
      title = 'Tunggu Dulu Ya!';
    } else if (evaluation.needsThinking) {
      bg = AppColors.warningBg;
      border = AppColors.spendBorder;
      fg = AppColors.warning;
      icon = Icons.lightbulb_rounded;
      title = 'Pikirkan Lagi Yuk!';
    } else {
      bg = AppColors.successBg;
      border = AppColors.success.withValues(alpha: 0.35);
      fg = AppColors.success;
      icon = Icons.check_circle_rounded;
      title = 'Boleh Banget!';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: fg),
              const SizedBox(width: 8),
              Text(
                title,
                style: AppTextStyles.title.copyWith(color: fg),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            evaluation.message,
            style: AppTextStyles.body.copyWith(color: AppColors.childTextPrimary),
          ),
          const SizedBox(height: 8),
          Text(
            evaluation.canAfford
                ? 'Sisa saldo nanti: ${AppFormat.rupiah(evaluation.remainingAfter)}'
                : 'Kurang: ${AppFormat.rupiah(evaluation.remainingAfter.abs())}',
            style: AppTextStyles.amountSmall.copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}
