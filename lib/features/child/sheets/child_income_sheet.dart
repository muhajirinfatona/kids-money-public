import 'package:flutter/material.dart';
import '../../../application/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/currency_input.dart';
import '../../../core/widgets/wallet_badge.dart';
import '../../../domain/models/kids_money_models.dart';

/// Shows a child-friendly bottom sheet to record money received.
Future<void> showChildIncomeSheet(BuildContext context, AppState state) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => _ChildIncomeSheet(state: state),
  );
}

class _ChildIncomeSheet extends StatefulWidget {
  const _ChildIncomeSheet({required this.state});

  final AppState state;

  @override
  State<_ChildIncomeSheet> createState() => _ChildIncomeSheetState();
}

class _ChildIncomeSheetState extends State<_ChildIncomeSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descController = TextEditingController(text: 'Uang Saku');

  bool _autoSplit = true;
  WalletType _selectedWallet = WalletType.save;
  bool _isSaving = false;

  static const _quickDescriptions = [
    'Uang Saku',
    'Hadiah',
    'Hasil Bantu',
    'THR / Angpao',
  ];

  @override
  void initState() {
    super.initState();
    _autoSplit = widget.state.settings.autoSplitIncome;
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
    final desc = _descController.text.trim().isEmpty
        ? 'Uang Masuk'
        : _descController.text.trim();

    setState(() => _isSaving = true);
    await widget.state.addMoney(
      amount: amount,
      description: desc,
      wallet: _autoSplit ? null : _selectedWallet,
      autoSplit: _autoSplit,
    );
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Yeay! Uang masuk ${AppFormat.rupiah(amount)} berhasil dicatat!',
        ),
        backgroundColor: AppColors.brandPrimary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.state.settings;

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
                          color: AppColors.successBg,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.savings_rounded,
                          color: AppColors.success,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Aku Dapat Uang!',
                              style: AppTextStyles.headingMedium,
                            ),
                            Text(
                              'Catat uang yang baru kamu terima',
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  CurrencyInput(
                    controller: _amountController,
                    label: 'Berapa jumlahnya?',
                    hintText: 'Contoh: 20000',
                    autofocus: true,
                    validator: (value) {
                      final amount = CurrencyInput.parseAmount(value ?? '');
                      if (amount <= 0) {
                        return 'Masukkan jumlah uang dulu ya!';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descController,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'Dari mana uangnya?',
                      hintText: 'Contoh: Uang Saku / Hadiah',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Tulis keterangannya ya!';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _quickDescriptions.map((label) {
                      final selected = _descController.text.trim() == label;
                      return ChoiceChip(
                        label: Text(label),
                        selected: selected,
                        onSelected: (_) {
                          setState(() {
                            _descController.text = label;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  const Text('Simpan ke dompet mana?', style: AppTextStyles.title),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () => setState(() => _autoSplit = !_autoSplit),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: _autoSplit
                            ? AppColors.brandPrimarySoft
                            : AppColors.parentSurfaceSubtle,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _autoSplit
                              ? AppColors.brandPrimary
                              : AppColors.parentBorder,
                          width: _autoSplit ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _autoSplit
                                ? Icons.auto_awesome_rounded
                                : Icons.account_balance_wallet_outlined,
                            color: _autoSplit
                                ? AppColors.brandPrimary
                                : AppColors.parentTextSecondary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Bagi Otomatis (${settings.spendRatio}% / ${settings.saveRatio}% / ${settings.shareRatio}%)',
                                  style: AppTextStyles.title.copyWith(fontSize: 14),
                                ),
                                const Text(
                                  'Langsung masuk ke Jajan, Tabungan & Berbagi',
                                  style: AppTextStyles.caption,
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _autoSplit,
                            onChanged: (v) => setState(() => _autoSplit = v),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (!_autoSplit) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: WalletType.values.map((wallet) {
                        final isSelected = _selectedWallet == wallet;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: wallet == WalletType.share ? 0 : 8,
                            ),
                            child: InkWell(
                              onTap: () => setState(() => _selectedWallet = wallet),
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                constraints: const BoxConstraints(minHeight: 56),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 10,
                                ),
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
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      wallet.icon,
                                      size: 20,
                                      color: isSelected
                                          ? WalletBadge.fgColor(wallet)
                                          : AppColors.parentTextSecondary,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      wallet.label,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: isSelected
                                            ? WalletBadge.fgColor(wallet)
                                            : AppColors.parentTextSecondary,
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
                  ],
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _isSaving ? null : _submit,
                      icon: const Icon(Icons.check_circle_rounded),
                      label: Text(_isSaving ? 'Menyimpan...' : 'Simpan Uangku'),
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
