import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Indonesian Rupiah input field with quick nominal preset chips.
class CurrencyInput extends StatelessWidget {
  const CurrencyInput({
    super.key,
    required this.controller,
    this.label = 'Nominal',
    this.hintText = 'Masukkan jumlah rupiah',
    this.presets = const [5000, 10000, 20000, 50000],
    this.onAmountChanged,
    this.validator,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String label;
  final String hintText;
  final List<int> presets;
  final ValueChanged<int>? onAmountChanged;
  final FormFieldValidator<String>? validator;
  final bool autofocus;

  /// Extracts integer amount from raw text.
  static int parseAmount(String text) {
    final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(digits) ?? 0;
  }

  void _selectPreset(int amount) {
    controller.text = amount.toString();
    controller.selection = TextSelection.collapsed(
      offset: controller.text.length,
    );
    onAmountChanged?.call(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextFormField(
          controller: controller,
          autofocus: autofocus,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: AppTextStyles.amountMedium.copyWith(
            color: AppColors.parentTextPrimary,
          ),
          decoration: InputDecoration(
            labelText: label,
            hintText: hintText,
            prefixText: 'Rp ',
            prefixStyle: AppTextStyles.amountMedium.copyWith(
              color: AppColors.parentTextSecondary,
            ),
          ),
          validator: validator,
          onChanged: (value) => onAmountChanged?.call(parseAmount(value)),
        ),
        if (presets.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: presets.map((amount) {
              return OutlinedButton(
                onPressed: () => _selectPreset(amount),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  backgroundColor: AppColors.parentSurfaceSubtle,
                  side: const BorderSide(color: AppColors.parentBorder),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  AppFormat.rupiah(amount),
                  style: AppTextStyles.amountSmall.copyWith(
                    color: AppColors.brandPrimary,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }
}
