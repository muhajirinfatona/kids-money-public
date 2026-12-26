import 'package:flutter/material.dart';
import '../../../application/app_state.dart';
import '../../../core/theme/app_theme.dart';
import 'sheet_container.dart';

/// Opens a modal bottom sheet to add a new child profile.
Future<void> showAddChildSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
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

  static const _avatars = ['🧑🏻', '👧🏻', '👦🏻', '🧒🏻', '🦊', '🐼', '🦁', '🐰'];
  static const _ageGroups = ['5-7', '8-10', '11-13', '14+'];

  String _selectedAvatar = _avatars.first;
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
      avatar: _selectedAvatar,
    );

    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Profil $name berhasil ditambahkan!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ParentSheetContainer(
      title: 'Tambah Profil Anak',
      subtitle: 'Buat akun belajar finansial untuk anak Anda',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pilih Avatar', style: AppTextStyles.title),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _avatars.map((avatar) {
                final selected = avatar == _selectedAvatar;
                return InkWell(
                  onTap: () => setState(() => _selectedAvatar = avatar),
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
                    child: Text(avatar, style: const TextStyle(fontSize: 24)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama Panggilan Anak',
                hintText: 'Contoh: Raka atau Dina',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama anak wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 18),
            Text('Rentang Usia', style: AppTextStyles.title),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _ageGroups.map((age) {
                final selected = age == _selectedAge;
                return ChoiceChip(
                  label: Text('$age tahun'),
                  selected: selected,
                  onSelected: (_) => setState(() => _selectedAge = age),
                  selectedColor: AppColors.brandPrimarySoft,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? AppColors.brandPrimary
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
                child: Text(_isSaving ? 'Menyimpan...' : 'Simpan Profil Anak'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
