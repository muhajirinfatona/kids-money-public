import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../application/app_state.dart';
import '../theme/app_theme.dart';

/// Shows a 4-digit Parent PIN verification modal with numeric keypad.
/// Returns `true` if the user entered the correct PIN.
Future<bool> showParentPinDialog(BuildContext context, AppState state) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => _ParentPinSheet(state: state),
  );
  return result ?? false;
}

class _ParentPinSheet extends StatefulWidget {
  const _ParentPinSheet({required this.state});

  final AppState state;

  @override
  State<_ParentPinSheet> createState() => _ParentPinSheetState();
}

class _ParentPinSheetState extends State<_ParentPinSheet>
    with SingleTickerProviderStateMixin {
  String _pin = '';
  String? _error;
  late final AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _onDigit(String digit) {
    if (_pin.length >= 4) return;
    setState(() {
      _pin += digit;
      _error = null;
    });

    if (_pin.length == 4) {
      if (widget.state.verifyPin(_pin)) {
        Navigator.of(context).pop(true);
      } else {
        _shakeController.forward(from: 0);
        setState(() {
          _error = 'PIN salah, silakan coba lagi.';
          _pin = '';
        });
      }
    }
  }

  void _onBackspace() {
    if (_pin.isEmpty) return;
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _error = null;
    });
  }

  void _onClear() {
    if (_pin.isEmpty && _error == null) return;
    setState(() {
      _pin = '';
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.parentBorder,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: AppColors.brandPrimarySoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.lock_rounded,
                    color: AppColors.brandPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Masukkan PIN Orang Tua',
                  style: AppTextStyles.headingMedium,
                ),
                const SizedBox(height: 4),
                const Text(
                  'PIN default: 1234',
                  style: AppTextStyles.caption,
                ),
                const SizedBox(height: 20),
                AnimatedBuilder(
                  animation: _shakeController,
                  builder: (context, child) {
                    final offset = math.sin(_shakeController.value * math.pi * 4) *
                        10 *
                        (1 - _shakeController.value);
                    return Transform.translate(
                      offset: Offset(offset, 0),
                      child: child,
                    );
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(4, (index) {
                      final filled = index < _pin.length;
                      final hasError = _error != null;
                      return Container(
                        width: 18,
                        height: 18,
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: filled
                              ? AppColors.brandPrimary
                              : Colors.transparent,
                          border: Border.all(
                            width: 2,
                            color: hasError
                                ? AppColors.danger
                                : filled
                                    ? AppColors.brandPrimary
                                    : AppColors.parentBorder,
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 20,
                  child: _error != null
                      ? Text(
                          _error!,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.danger,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: 12),
                _buildKeypad(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKeypad() {
    final rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['C', '0', '⌫'],
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: rows.map((row) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: row.map((key) {
              return _KeypadButton(
                label: key,
                isAction: key == 'C' || key == '⌫',
                onTap: () {
                  if (key == 'C') {
                    _onClear();
                  } else if (key == '⌫') {
                    _onBackspace();
                  } else {
                    _onDigit(key);
                  }
                },
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}

class _KeypadButton extends StatelessWidget {
  const _KeypadButton({
    required this.label,
    required this.onTap,
    this.isAction = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool isAction;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76,
      height: 54,
      child: Material(
        color: isAction
            ? AppColors.parentSurfaceSubtle
            : AppColors.parentSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.parentBorder),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Center(
            child: label == '⌫'
                ? const Icon(
                    Icons.backspace_outlined,
                    size: 20,
                    color: AppColors.parentTextSecondary,
                  )
                : Text(
                    label,
                    style: AppTextStyles.amountLarge.copyWith(
                      color: isAction
                          ? AppColors.parentTextSecondary
                          : AppColors.parentTextPrimary,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
