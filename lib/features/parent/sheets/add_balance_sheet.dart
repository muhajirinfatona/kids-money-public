import 'package:flutter/material.dart';
import '../../../application/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/currency_input.dart';
import '../../../core/widgets/wallet_badge.dart';
import '../../../domain/models/kids_money_models.dart';
import 'sheet_container.dart';

/// Opens a modal bottom sheet to add balance (with optional 30/50/20 auto-split)
/// or record an expense for the currently selected child.
Future<void> showAddBalanceSheet(
  BuildContext context, {
  bool isExpense = false,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _AddBalanceSheet(isExpense: isExpense),
  );
}

class _AddBalanceSheet extends StatefulWidget {
  const _AddBalanceSheet({required this.isExpense});

  final bool isExpense;

  @override
  State<_AddBalanceSheet> createState() => _AddBalanceSheetState();
}

class _AddBalanceSheetState extends State<_AddBalanceSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descController = TextEditingController();

  late bool _autoSplit;
  WalletType _selectedWallet = WalletType.spend;
  bool _initializedFromState = false;
  bool _isSaving = false;
  String? _errorBanner;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initializedFromState) {
      final state = AppScope.of(context);
      _autoSplit = !widget.isExpense && state.settings.autoSplitIncome;
      _selectedWallet = widget.isExpense ? WalletType.spend : WalletType.save;
      _initializedFromState = true;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _errorBanner = null);
    if (!_formKey.currentState!.validate() || _isSaving) return;

    final amount = CurrencyInput.parseAmount(_amountController.text);
    final state = AppScope.of(context);
    final desc = _descController.text.trim().isNotEmpty
        ? _descController.text.trim()
        : (widget.isExpense
            ? 'Pengeluaran ${_selectedWallet.label}'
            : (_autoSplit
                ? 'Uang saku untuk ${state.selectedChild.name}'
                : 'Tambah saldo ${_selectedWallet.label}'));

    setState(() => _isSaving = true);

    if (widget.isExpense) {
      final available = state.selectedBalance.amountFor(_selectedWallet);
      if (amount > available) {
        setState(() {
          _isSaving = false;
          _errorBanner =
              'Saldo dompet ${_selectedWallet.label} tidak cukup (tersedia ${AppFormat.rupiah(available)}).';
        });
        return;
      }

      final ok = await state.spendMoney(
        amount: amount,
        description: desc,
        wallet: _selectedWallet,
      );
      if (!mounted) return;
      if (!ok) {
        setState(() {
          _isSaving = false;
          _errorBanner = 'Gagal mencatat pengeluaran. Periksa kembali saldo.';
        });
        return;
      }
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Pengeluaran ${AppFormat.rupiah(amount)} dari ${_selectedWallet.label} tercatat.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      await state.addMoney(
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
            _autoSplit
                ? 'Saldo ${AppFormat.rupiah(amount)} dibagi otomatis ke 3 dompet!'
                : 'Saldo ${AppFormat.rupiah(amount)} ditambahkan ke ${_selectedWallet.label}.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final child = state.selectedChild;
    final settings = state.settings;
    final balance = state.selectedBalance;
    final amount = CurrencyInput.parseAmount(_amountController.text);

    return ParentSheetContainer(
      title: widget.isExpense ? 'Catat Pengeluaran' : 'Tambah Saldo',
      subtitle: 'Untuk ${child.avatar} ${child.name}',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_errorBanner != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.dangerBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.danger.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: AppColors.danger,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorBanner!,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.danger,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
            CurrencyInput(
              controller: _amountController,
              autofocus: true,
              onAmountChanged: (_) => setState(() {}),
              validator: (value) {
                final parsed = CurrencyInput.parseAmount(value ?? '');
                if (parsed <= 0) {
                  return 'Masukkan nominal lebih dari Rp0';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descController,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Keterangan',
                hintText: widget.isExpense
                    ? 'Contoh: Beli buku gambar'
                    : 'Contoh: Uang saku mingguan',
              ),
            ),
            if (!widget.isExpense) ...[
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.parentSurfaceSubtle,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.parentBorder),
                ),
                child: SwitchListTile(
                  value: _autoSplit,
                  onChanged: (val) => setState(() => _autoSplit = val),
                  title: Text(
                    'Bagi Otomatis (${settings.spendRatio}/${settings.saveRatio}/${settings.shareRatio})',
                    style: AppTextStyles.title.copyWith(fontSize: 14),
                  ),
                  subtitle: Text(
                    'Sebar ke Jajan, Tabungan, dan Berbagi secara otomatis',
                    style: AppTextStyles.caption,
                  ),
                ),
              ),
              if (_autoSplit && amount > 0) ...[
                const SizedBox(height: 12),
                _AutoSplitPreview(amount: amount, settings: settings),
              ],
            ],
            if (widget.isExpense || !_autoSplit) ...[
              const SizedBox(height: 16),
              Text(
                widget.isExpense ? 'Ambil dari Dompet' : 'Tujuan Dompet',
                style: AppTextStyles.title,
              ),
              const SizedBox(height: 10),
              ...WalletType.values.map((wallet) {
                final selected = wallet == _selectedWallet;
                final walletBalance = balance.amountFor(wallet);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: () => setState(() => _selectedWallet = wallet),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? WalletBadge.bgColor(wallet)
                            : AppColors.parentSurface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected
                              ? WalletBadge.borderColor(wallet)
                              : AppColors.parentBorder,
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            wallet.icon,
                            size: 20,
                            color: WalletBadge.fgColor(wallet),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              wallet.label,
                              style: AppTextStyles.title.copyWith(fontSize: 14),
                            ),
                          ),
                          Text(
                            AppFormat.rupiah(walletBalance),
                            style: AppTextStyles.amountSmall.copyWith(
                              color: AppColors.parentTextSecondary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            selected
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            color: selected
                                ? AppColors.brandPrimary
                                : AppColors.parentTextMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isSaving ? null : _submit,
                style: widget.isExpense
                    ? FilledButton.styleFrom(
                        backgroundColor: AppColors.danger,
                      )
                    : null,
                child: Text(
                  _isSaving
                      ? 'Menyimpan...'
                      : (widget.isExpense
                          ? 'Simpan Pengeluaran'
                          : 'Simpan Saldo'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AutoSplitPreview extends StatelessWidget {
  const _AutoSplitPreview({required this.amount, required this.settings});

  final int amount;
  final ParentSettings settings;

  @override
  Widget build(BuildContext context) {
    final totalRatio = settings.totalRatio <= 0 ? 100 : settings.totalRatio;
    final spendPart = (amount * settings.spendRatio / totalRatio).round();
    final sharePart = (amount * settings.shareRatio / totalRatio).round();
    final savePart = amount - spendPart - sharePart;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.brandPrimarySoft.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _SplitChip(label: 'Jajan', amount: spendPart),
          _SplitChip(label: 'Tabungan', amount: savePart),
          _SplitChip(label: 'Berbagi', amount: sharePart),
        ],
      ),
    );
  }
}

class _SplitChip extends StatelessWidget {
  const _SplitChip({required this.label, required this.amount});

  final String label;
  final int amount;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: AppTextStyles.caption),
        const SizedBox(height: 2),
        Text(
          AppFormat.rupiah(amount),
          style: AppTextStyles.amountSmall.copyWith(
            color: AppColors.brandPrimary,
          ),
        ),
      ],
    );
  }
}
