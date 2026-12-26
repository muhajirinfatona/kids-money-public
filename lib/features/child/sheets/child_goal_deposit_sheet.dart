import 'package:flutter/material.dart';
import '../../../application/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/currency_input.dart';
import '../../../domain/models/kids_money_models.dart';

/// Shows a bottom sheet to transfer money from Tabungan into a SavingsGoal.
Future<void> showChildGoalDepositSheet(
  BuildContext context,
  AppState state, {
  SavingsGoal? initialGoal,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => _ChildGoalDepositSheet(
      state: state,
      initialGoal: initialGoal,
    ),
  );
}

class _ChildGoalDepositSheet extends StatefulWidget {
  const _ChildGoalDepositSheet({
    required this.state,
    this.initialGoal,
  });

  final AppState state;
  final SavingsGoal? initialGoal;

  @override
  State<_ChildGoalDepositSheet> createState() => _ChildGoalDepositSheetState();
}

class _ChildGoalDepositSheetState extends State<_ChildGoalDepositSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();

  String? _selectedGoalId;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final goals = widget.state.selectedGoals;
    if (widget.initialGoal != null) {
      _selectedGoalId = widget.initialGoal!.id;
    } else if (goals.isNotEmpty) {
      _selectedGoalId = goals.first.id;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submit(SavingsGoal goal) async {
    if (!_formKey.currentState!.validate() || _isSaving) return;
    final amount = CurrencyInput.parseAmount(_amountController.text);

    setState(() => _isSaving = true);
    final ok = await widget.state.fundGoal(
      goalId: goal.id,
      amount: amount,
      fromWallet: WalletType.save,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Hebat! ${AppFormat.rupiah(amount)} berhasil masuk ke "${goal.title}"!',
          ),
          backgroundColor: AppColors.brandPrimary,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Saldo Tabungan belum cukup nih.'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final goals = widget.state.selectedGoals;
    final saveBalance = widget.state.selectedBalance.save;

    if (goals.isEmpty) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Belum ada target impian. Yuk minta Orang Tua buatkan target impianmu!',
                textAlign: TextAlign.center,
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Tutup'),
              ),
            ],
          ),
        ),
      );
    }

    final selectedGoal = goals.firstWhere(
      (g) => g.id == _selectedGoalId,
      orElse: () => goals.first,
    );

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
                          color: AppColors.saveBg,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: Text(
                            selectedGoal.icon,
                            style: const TextStyle(fontSize: 22),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Isi Tabungan Impian',
                              style: AppTextStyles.headingMedium,
                            ),
                            Text(
                              'Saldo Tabungan tersedia: ${AppFormat.rupiah(saveBalance)}',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.saveFg,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (goals.length > 1) ...[
                    const SizedBox(height: 16),
                    const Text('Pilih Impian:', style: AppTextStyles.title),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: goals.map((g) {
                        final isSelected = g.id == selectedGoal.id;
                        return ChoiceChip(
                          label: Text('${g.icon} ${g.title}'),
                          selected: isSelected,
                          onSelected: (_) =>
                              setState(() => _selectedGoalId = g.id),
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFFCD34D)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${selectedGoal.icon} ${selectedGoal.title}',
                          style: AppTextStyles.title,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Terkumpul ${AppFormat.rupiah(selectedGoal.current)} dari ${AppFormat.rupiah(selectedGoal.target)}',
                          style: AppTextStyles.caption,
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: selectedGoal.progress,
                            minHeight: 8,
                            backgroundColor: const Color(0xFFFEF3C7),
                            color: AppColors.brandAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  CurrencyInput(
                    controller: _amountController,
                    label: 'Mau isi berapa?',
                    hintText: 'Masukkan jumlah dari Tabungan',
                    autofocus: true,
                    validator: (value) {
                      final amount = CurrencyInput.parseAmount(value ?? '');
                      if (amount <= 0) {
                        return 'Masukkan jumlah uangnya dulu ya!';
                      }
                      if (amount > saveBalance) {
                        return 'Saldo Tabungan (${AppFormat.rupiah(saveBalance)}) belum cukup!';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed:
                          _isSaving ? null : () => _submit(selectedGoal),
                      icon: const Icon(Icons.flag_rounded),
                      label: Text(
                        _isSaving ? 'Memindahkan...' : 'Masukkan ke Impian',
                      ),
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
