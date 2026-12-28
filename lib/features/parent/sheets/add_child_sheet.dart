import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../application/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/figma_avatar.dart';
import '../../../domain/models/kids_money_models.dart';
import 'sheet_container.dart';

Future<void> showAddChildSheet(
  BuildContext context, {
  ChildProfile? initialChild,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _AddChildSheet(initialChild: initialChild),
  );
}

class _AddChildSheet extends StatefulWidget {
  const _AddChildSheet({this.initialChild});

  final ChildProfile? initialChild;

  @override
  State<_AddChildSheet> createState() => _AddChildSheetState();
}

class _AddChildSheetState extends State<_AddChildSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _picker = ImagePicker();

  static const _ageGroups = ['5-7', '8-10', '11-13', '14+'];
  static const _personPresets = [
    'person_1',
    'person_2',
    'person_3',
    'person_4',
  ];

  String _selectedAvatar = kAvatarColors.first.id;
  String? _photoDataUri;
  String _selectedAge = _ageGroups[1];
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final child = widget.initialChild;
    if (child != null) {
      _nameController.text = child.name;
      if (_ageGroups.contains(child.age)) {
        _selectedAge = child.age;
      }
      if (child.avatar.startsWith('data:image/')) {
        _photoDataUri = child.avatar;
      } else {
        _selectedAvatar = child.avatar;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 256,
        maxHeight: 256,
        imageQuality: 75,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _photoDataUri = 'data:image/jpeg;base64,${base64Encode(bytes)}';
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal mengambil foto dari galeri.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;
    setState(() => _isSaving = true);

    final state = AppScope.of(context);
    final name = _nameController.text.trim();
    final initialChild = widget.initialChild;
    if (initialChild != null) {
      await state.updateChild(
        childId: initialChild.id,
        name: name,
        age: _selectedAge,
        avatar: _photoDataUri ?? _selectedAvatar,
      );
    } else {
      await state.addChild(
        name: name,
        age: _selectedAge,
        avatar: _photoDataUri ?? _selectedAvatar,
      );
    }

    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          initialChild != null
              ? 'Profil $name diperbarui'
              : 'Profil $name ditambahkan',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final previewAvatar = _photoDataUri ?? _selectedAvatar;
    final isEditing = widget.initialChild != null;

    return ParentSheetContainer(
      title: isEditing ? 'Edit profil anak' : 'Tambah profil anak',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                FigmaAvatar(
                  avatar: previewAvatar,
                  name: _nameController.text,
                  size: 56,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _pickPhoto,
                        icon: const Icon(Icons.photo_camera_outlined, size: 18),
                        label: Text(
                          _photoDataUri == null ? 'Pilih foto' : 'Ganti foto',
                        ),
                      ),
                      if (_photoDataUri != null)
                        TextButton(
                          onPressed: () => setState(() => _photoDataUri = null),
                          child: const Text('Hapus'),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => setState(() {}),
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
            if (_photoDataUri == null) ...[
              const SizedBox(height: 16),
              const Text('Avatar & warna', style: AppTextStyles.title),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ...kAvatarColors.map((opt) {
                    final selected = opt.id == _selectedAvatar;
                    return ChoiceChip(
                      selected: selected,
                      showCheckmark: false,
                      label: Text(opt.label),
                      avatar: FigmaAvatar(
                        avatar: opt.id,
                        name: _nameController.text.isNotEmpty
                            ? _nameController.text
                            : opt.label,
                        size: 24,
                      ),
                      onSelected: (_) =>
                          setState(() => _selectedAvatar = opt.id),
                    );
                  }),
                  ..._personPresets.map((preset) {
                    final selected = preset == _selectedAvatar;
                    return InkWell(
                      onTap: () => setState(() => _selectedAvatar = preset),
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected
                                ? AppColors.brandPrimary
                                : AppColors.parentBorder,
                            width: selected ? 2 : 1,
                          ),
                        ),
                        child: FigmaAvatar(
                          avatar: preset,
                          size: 36,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ],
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
                child: Text(
                  _isSaving
                      ? 'Menyimpan...'
                      : (isEditing ? 'Simpan perubahan' : 'Simpan'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
