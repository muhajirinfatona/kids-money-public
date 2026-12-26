import 'package:flutter/material.dart';
import '../../../application/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/currency_input.dart';
import '../../../core/widgets/wallet_badge.dart';
import '../../../domain/models/kids_money_models.dart';

/// Shows a child-friendly bottom sheet to record spending from Jajan or Berbagi.
Future<void> showChildExpenseSheet(
  BuildContext context,
  AppState state, {
  WalletType initialWallet = WalletType.spend,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => _ChildExpenseSheet(
      state: state,
      initialWallet: initialWallet == WalletType.save
          ? WalletType.spend
          : initialWallet,
    ),
  );
}

class _ChildExpenseSheet extends StatefulWidget {
  const _ChildExpenseSheet({
    required this.state,
    required this.initialWallet,
  });

  final AppState state;
  final WalletType initialWallet;

  @override
  State<_ChildExpenseSheet> createState() => _ChildExpenseSheetState();
}

class _ChildExpenseSheetState extends State<_ChildExpenseSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descController = TextEditingController();

  late WalletType _selectedWallet;
  bool _isSaving = false;
  int _typedAmount = 0;

  @override
  void initState() {
    super.initState();
    _selectedWallet = widget.initialWallet;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;
    final amount = CurrencyInput.parseAmount(_amountController.text);
    final available = widget.state.selectedBalance.amountFor(_selectedWallet);
    if (amount > available) return;

    final desc = _descController.text.trim();
    setState(() => _isSaving = true);
    final ok = await widget.state.spendMoney(
      amount: amount,
      description: desc,
      wallet: _selectedWallet,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Catatan "$desc" (${AppFormat.rupiah(amount)}) tersimpan!',
          ),
          backgroundColor: AppColors.brandPrimary,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Saldo belum cukup untuk pengeluaran ini.'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final balance = widget.state.selectedBalance;
    final available = balance.amountFor(_selectedWallet);
    final isBigSpend = _typedAmount > 0 &&
        _typedAmount <= available &&
        available > 0 &&
        _typedAmount >= (available * 0.5);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Form(
              key: _formKey,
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
                          color: AppColors.spendBg,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.shopping_bag_rounded,
                          color: AppColors.spendFg,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Aku Beli Sesuatu',
                              style: AppTextStyles.headingMedium,
                            ),
                            Text(
                              'Pakai dari dompet Jajan atau Berbagi',
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Text('Pakai dari dompet:', style: AppTextStyles.title),
                  const SizedBox(height: 8),
                  Row(
                    children: [WalletType.spend, WalletType.share].map((wallet) {
                      final isSelected = _selectedWallet == wallet;
                      final walletBal = balance.amountFor(wallet);
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: wallet == WalletType.spend ? 10 : 0,
                          ),
                          child: InkWell(
                            onTap: () => setState(() => _selectedWallet = wallet),
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 64),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? WalletBadge.bgColor(wallet)
                                    : AppColors.parentSurfaceSubtle,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isSelected
                                      ? WalletBadge.borderColor(wallet)
                                      : AppColors.parentBorder,
                                  width: isSelected ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        wallet.icon,
                                        size: 18,
                                        color: WalletBadge.fgColor(wallet),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        wallet.label,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: WalletBadge.fgColor(wallet),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    AppFormat.rupiah(walletBal),
                                    style: AppTextStyles.amountSmall.copyWith(
                                      color: AppColors.childTextPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  CurrencyInput(
                    controller: _amountController,
                    label: 'Harganya berapa?',
                    hintText: 'Contoh: 10000',
                    autofocus: true,
                    onAmountChanged: (val) => setState(() => _typedAmount = val),
                    validator: (value) {
                      final amount = CurrencyInput.parseAmount(value ?? '');
                      if (amount <= 0) {
                        return 'Masukkan harga barangnya ya!';
                      }
                      if (amount > available) {
                        return 'Saldo ${_selectedWallet.label} (${AppFormat.rupiah(available)}) belum cukup!';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _descController,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      labelText: _selectedWallet == WalletType.share
                          ? 'Berbagi untuk apa?'
                          : 'Beli apa?',
                      hintText: _selectedWallet == WalletType.share
                          ? 'Contoh: Sedekah / Kado teman'
                          : 'Contoh: Beli pensil warna',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Tulis nama barang atau kegiatannya ya!';
                      }
                      return null;
                    },
                  ),
                  if (isBigSpend) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.warningBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.spendBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.lightbulb_outline_rounded,
                            color: AppColors.warning,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Ini lebih dari separuh saldo ${_selectedWallet.label} kamu. Pastikan kamu benar-benar membutuhkannya ya!',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.warning,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _isSaving ? null : _submit,
                      icon: const Icon(Icons.check_rounded),
                      label: Text(_isSaving ? 'Menyimpan...' : 'Catat Pengeluaran'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
