import 'package:flutter/material.dart';
import '../../../application/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/currency_input.dart';
import 'sheet_container.dart';

/// Opens a modal bottom sheet to create a new savings goal for the selected child.
Future<void> showCreateGoalSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _CreateGoalSheet(),
  );
}

class _CreateGoalSheet extends StatefulWidget {
  const _CreateGoalSheet();

  @override
  State<_CreateGoalSheet> createState() => _CreateGoalSheetState();
}

class _CreateGoalSheetState extends State<_CreateGoalSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _targetController = TextEditingController(text: '100000');

  static const _icons = ['🎯', '🚲', '📚', '🎮', '⚽', '🎨', '🎸', '✈️'];
  String _selectedIcon = _icons.first;
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;
    final target = CurrencyInput.parseAmount(_targetController.text);

    setState(() => _isSaving = true);
    final state = AppScope.of(context);
    await state.addGoal(
      title: _titleController.text.trim(),
      target: target,
      icon: _selectedIcon,
    );

    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Target impian ${AppFormat.rupiah(target)} berhasil dibuat!',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final child = AppScope.of(context).selectedChild;

    return ParentSheetContainer(
      title: 'Tambah Target Impian',
      subtitle: 'Untuk ${child.avatar} ${child.name}',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pilih Ikon', style: AppTextStyles.title),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _icons.map((icon) {
                final selected = icon == _selectedIcon;
                return InkWell(
                  onTap: () => setState(() => _selectedIcon = icon),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.brandPrimarySoft
                          : AppColors.parentSurfaceSubtle,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected
                            ? AppColors.brandPrimary
                            : AppColors.parentBorder,
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: Text(icon, style: const TextStyle(fontSize: 22)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nama Impian',
                hintText: 'Contoh: Sepeda Lipat Baru',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama target impian wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            CurrencyInput(
              controller: _targetController,
              label: 'Target Dana',
              presets: const [50000, 100000, 250000, 500000],
              validator: (value) {
                if (CurrencyInput.parseAmount(value ?? '') <= 0) {
                  return 'Target harus lebih dari Rp0';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isSaving ? null : _submit,
                child: Text(_isSaving ? 'Menyimpan...' : 'Simpan Target Impian'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
