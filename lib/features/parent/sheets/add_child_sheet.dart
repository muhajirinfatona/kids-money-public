import 'package:flutter/material.dart';
import '../../../application/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/figma_avatar.dart';
import 'sheet_container.dart';

Future<void> showAddChildSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _AddChildSheet(),
  );
}

class _AddChildSheet extends StatefulWidget {
  const _AddChildSheet();

  @override
  State<_AddChildSheet> createState() => _AddChildSheetState();
}

class _AddChildSheetState extends State<_AddChildSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  static const _ageGroups = ['5-7', '8-10', '11-13', '14+'];

  String _selectedColor = kAvatarColors.first.id;
  String _selectedAge = _ageGroups[1];
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;
    setState(() => _isSaving = true);

    final state = AppScope.of(context);
    final name = _nameController.text.trim();
    await state.addChild(
      name: name,
      age: _selectedAge,
      avatar: _selectedColor,
    );

    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Profil $name ditambahkan'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ParentSheetContainer(
      title: 'Tambah profil anak',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama anak',
                hintText: 'Contoh: Raka',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: (val) {
                if (val == null || val.trim().length < 2) {
                  return 'Masukkan nama minimal 2 huruf';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            const Text('Warna profil', style: AppTextStyles.title),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: kAvatarColors.map((opt) {
                final selected = opt.id == _selectedColor;
                return ChoiceChip(
                  selected: selected,
                  label: Text(opt.label),
                  avatar: FigmaAvatar(
                    avatar: opt.id,
                    name: _nameController.text.isNotEmpty
                        ? _nameController.text
                        : opt.label,
                    size: 24,
                  ),
                  onSelected: (_) => setState(() => _selectedColor = opt.id),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Text('Usia', style: AppTextStyles.title),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _ageGroups.map((age) {
                final selected = age == _selectedAge;
                return ChoiceChip(
                  selected: selected,
                  label: Text('$age thn'),
                  onSelected: (_) => setState(() => _selectedAge = age),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isSaving ? null : _submit,
                child: Text(_isSaving ? 'Menyimpan...' : 'Simpan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
