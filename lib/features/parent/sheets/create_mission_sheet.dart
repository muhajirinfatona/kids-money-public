import 'package:flutter/material.dart';
import '../../../application/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/currency_input.dart';
import '../../../core/widgets/wallet_badge.dart';
import '../../../domain/models/kids_money_models.dart';
import 'sheet_container.dart';

/// Opens a modal bottom sheet to create a new mission for the selected child.
Future<void> showCreateMissionSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _CreateMissionSheet(),
  );
}

class _CreateMissionSheet extends StatefulWidget {
  const _CreateMissionSheet();

  @override
  State<_CreateMissionSheet> createState() => _CreateMissionSheetState();
}

class _CreateMissionSheetState extends State<_CreateMissionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _rewardController = TextEditingController(text: '10000');

  WalletType _targetWallet = WalletType.save;
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _rewardController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;
    final reward = CurrencyInput.parseAmount(_rewardController.text);

    setState(() => _isSaving = true);
    final state = AppScope.of(context);
    await state.addMission(
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      reward: reward,
      targetWallet: _targetWallet,
    );

    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Misi baru dengan hadiah ${AppFormat.rupiah(reward)} dibuat!',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final child = AppScope.of(context).selectedChild;

    return ParentSheetContainer(
      title: 'Buat Misi Baru',
      subtitle: 'Untuk ${child.avatar} ${child.name}',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Judul Misi',
                hintText: 'Contoh: Merapikan kamar tidur selama 3 hari',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Judul misi wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Catatan (Opsional)',
                hintText: 'Tambahkan detail agar anak mudah memahami',
              ),
            ),
            const SizedBox(height: 16),
            CurrencyInput(
              controller: _rewardController,
              label: 'Hadiah Misi',
              presets: const [5000, 10000, 15000, 25000],
              validator: (value) {
                if (CurrencyInput.parseAmount(value ?? '') <= 0) {
                  return 'Hadiah harus lebih dari Rp0';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Text('Masuk ke Dompet', style: AppTextStyles.title),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: WalletType.values.map((wallet) {
                final selected = wallet == _targetWallet;
                return ChoiceChip(
                  label: Text(wallet.label),
                  selected: selected,
                  onSelected: (_) => setState(() => _targetWallet = wallet),
                  selectedColor: WalletBadge.bgColor(wallet),
                  side: BorderSide(
                    color: selected
                        ? WalletBadge.borderColor(wallet)
                        : AppColors.parentBorder,
                  ),
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? WalletBadge.fgColor(wallet)
                        : AppColors.parentTextSecondary,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isSaving ? null : _submit,
                child: Text(_isSaving ? 'Menyimpan...' : 'Buat Misi'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
