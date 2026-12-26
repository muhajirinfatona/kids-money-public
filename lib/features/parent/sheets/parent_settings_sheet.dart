import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../application/app_state.dart';
import '../../../core/theme/app_theme.dart';
import 'sheet_container.dart';

/// Opens a modal bottom sheet for parent preferences, auto-split, and PIN change.
Future<void> showParentSettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _ParentSettingsSheet(),
  );
}

class _ParentSettingsSheet extends StatefulWidget {
  const _ParentSettingsSheet();

  @override
  State<_ParentSettingsSheet> createState() => _ParentSettingsSheetState();
}

class _ParentSettingsSheetState extends State<_ParentSettingsSheet> {
  final _currentPinController = TextEditingController();
  final _newPinController = TextEditingController();

  late bool _autoSplitIncome;
  late bool _requireApprovalForSpend;
  late bool _weeklyAllowanceReminder;
  bool _initialized = false;
  bool _isSaving = false;
  String? _pinError;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final settings = AppScope.of(context).settings;
      _autoSplitIncome = settings.autoSplitIncome;
      _requireApprovalForSpend = settings.requireApprovalForSpend;
      _weeklyAllowanceReminder = settings.weeklyAllowanceReminder;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _currentPinController.dispose();
    _newPinController.dispose();
    super.dispose();
  }

  Future<void> _saveSettings() async {
    if (_isSaving) return;
    setState(() {
      _isSaving = true;
      _pinError = null;
    });

    final state = AppScope.of(context);
    await state.updateSettings(
      autoSplitIncome: _autoSplitIncome,
      requireApprovalForSpend: _requireApprovalForSpend,
      weeklyAllowanceReminder: _weeklyAllowanceReminder,
    );

    final currentPin = _currentPinController.text.trim();
    final newPin = _newPinController.text.trim();
    if (currentPin.isNotEmpty || newPin.isNotEmpty) {
      if (newPin.length != 4 || int.tryParse(newPin) == null) {
        setState(() {
          _isSaving = false;
          _pinError = 'PIN baru harus 4 digit angka.';
        });
        return;
      }
      final updated = await state.updatePin(currentPin, newPin);
      if (!updated) {
        setState(() {
          _isSaving = false;
          _pinError = 'PIN saat ini tidak sesuai (default demo: 1234).';
        });
        return;
      }
    }

    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pengaturan orang tua berhasil disimpan.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ParentSheetContainer(
      title: 'Pengaturan & PIN',
      subtitle: 'Atur pembagian dompet, persetujuan, dan PIN orang tua',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppColors.parentSurfaceSubtle,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.parentBorder),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  value: _autoSplitIncome,
                  onChanged: (v) => setState(() => _autoSplitIncome = v),
                  title: const Text('Bagi Otomatis Pemasukan'),
                  subtitle: const Text('Default 30% Jajan • 50% Tabungan • 20% Berbagi'),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  value: _requireApprovalForSpend,
                  onChanged: (v) =>
                      setState(() => _requireApprovalForSpend = v),
                  title: const Text('Persetujuan Belanja Anak'),
                  subtitle: const Text('Minta konfirmasi orang tua saat anak belanja'),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  value: _weeklyAllowanceReminder,
                  onChanged: (v) =>
                      setState(() => _weeklyAllowanceReminder = v),
                  title: const Text('Pengingat Uang Saku Mingguan'),
                  subtitle: const Text('Ingatkan jadwal pembagian uang saku'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('Ubah PIN Orang Tua (Opsional)', style: AppTextStyles.title),
          const SizedBox(height: 4),
          Text(
            'PIN default demo: 1234',
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _currentPinController,
                  obscureText: true,
                  maxLength: 4,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'PIN Saat Ini',
                    counterText: '',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _newPinController,
                  obscureText: true,
                  maxLength: 4,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'PIN Baru (4 digit)',
                    counterText: '',
                  ),
                ),
              ),
            ],
          ),
          if (_pinError != null) ...[
            const SizedBox(height: 8),
            Text(
              _pinError!,
              style: AppTextStyles.caption.copyWith(color: AppColors.danger),
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _isSaving ? null : _saveSettings,
              child: Text(_isSaving ? 'Menyimpan...' : 'Simpan Pengaturan'),
            ),
          ),
        ],
      ),
    );
  }
}
