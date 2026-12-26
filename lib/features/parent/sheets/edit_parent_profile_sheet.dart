import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../application/app_state.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/error_messages.dart';
import '../../../core/widgets/figma_avatar.dart';
import 'sheet_container.dart';

Future<void> showEditParentProfileSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _EditParentProfileSheet(),
  );
}

class _EditParentProfileSheet extends StatefulWidget {
  const _EditParentProfileSheet();

  @override
  State<_EditParentProfileSheet> createState() =>
      _EditParentProfileSheetState();
}

class _EditParentProfileSheetState extends State<_EditParentProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  late final TextEditingController _nameController;

  static const _personPresets = [
    'person_1',
    'person_2',
    'person_3',
    'person_4',
  ];

  late String _selectedAvatar;
  String? _photoDataUri;
  bool _isSaving = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final state = AppScope.of(context);
    _nameController = TextEditingController(text: state.parentDisplayName);
    if (state.parentAvatar.startsWith('data:image/')) {
      _photoDataUri = state.parentAvatar;
      _selectedAvatar = kAvatarColors.first.id;
    } else {
      _selectedAvatar = state.parentAvatar;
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
    final avatar = _photoDataUri ?? _selectedAvatar;

    try {
      if (SupabaseConfig.isConfigured &&
          Supabase.instance.client.auth.currentUser != null) {
        await Supabase.instance.client.auth.updateUser(
          UserAttributes(
            data: {
              'full_name': name,
              'avatar': avatar,
            },
          ),
        );
      }
      state.updateParentProfile(name: name, avatar: avatar);
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil berhasil diperbarui'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppErrorFormatter.translate(e)),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final previewAvatar = _photoDataUri ?? _selectedAvatar;

    return ParentSheetContainer(
      title: 'Edit profil',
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
                labelText: 'Nama orang tua',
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
