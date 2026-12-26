import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AvatarColorOption {
  const AvatarColorOption({
    required this.id,
    required this.label,
    required this.bg,
    required this.fg,
  });

  final String id;
  final String label;
  final Color bg;
  final Color fg;
}

/// Pilihan warna avatar bersih tanpa gambar hewan (maksimal 3 warna utama).
const kAvatarColors = <AvatarColorOption>[
  AvatarColorOption(
    id: 'blue',
    label: 'Biru',
    bg: AppColors.brandPrimarySoft,
    fg: AppColors.brandPrimary,
  ),
  AvatarColorOption(
    id: 'amber',
    label: 'Kuning',
    bg: AppColors.brandAccentSoft,
    fg: AppColors.brandAccent,
  ),
  AvatarColorOption(
    id: 'neutral',
    label: 'Netral',
    bg: Color(0xFFE5E7EB),
    fg: Color(0xFF111827),
  ),
];

/// Avatar inisial modern yang bersih (tanpa hewan atau emoji).
class FigmaAvatar extends StatelessWidget {
  const FigmaAvatar({
    required this.avatar,
    this.name,
    this.size = 44,
    this.backgroundColor,
    this.foregroundColor,
    super.key,
  });

  final String avatar;
  final String? name;
  final double size;
  final Color? backgroundColor;
  final Color? foregroundColor;

  static AvatarColorOption _resolveColor(String value) {
    final lower = value.trim().toLowerCase();
    return switch (lower) {
      'amber' || 'duck' || 'fox' || 'tiger' || '👧🏻' => kAvatarColors[1],
      'neutral' || 'bear' || 'walrus' || '👩🏻' => kAvatarColors[2],
      _ => kAvatarColors[0],
    };
  }

  String _initialText() {
    final trimmedName = name?.trim() ?? '';
    if (trimmedName.isNotEmpty) {
      return trimmedName[0].toUpperCase();
    }
    final clean = avatar.trim();
    if (clean.length == 1 && RegExp(r'[A-Za-z0-9]').hasMatch(clean)) {
      return clean.toUpperCase();
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final palette = _resolveColor(avatar);
    final bg = backgroundColor ?? palette.bg;
    final fg = foregroundColor ?? palette.fg;
    final initial = _initialText();

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: initial.isNotEmpty
          ? Text(
              initial,
              style: TextStyle(
                fontSize: size * 0.42,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            )
          : Icon(
              Icons.person_rounded,
              size: size * 0.52,
              color: fg,
            ),
    );
  }
}
