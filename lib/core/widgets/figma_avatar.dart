import 'dart:convert';
import 'dart:typed_data';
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

/// Pilihan warna avatar bersih (maksimal 3 warna utama).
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

/// Avatar lingkaran: mendukung foto profil (base64 data URI) maupun inisial.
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

  static Uint8List? decodePhotoBytes(String value) {
    if (!value.startsWith('data:image/')) return null;
    final commaIdx = value.indexOf(',');
    if (commaIdx < 0 || commaIdx + 1 >= value.length) return null;
    try {
      return base64Decode(value.substring(commaIdx + 1));
    } catch (_) {
      return null;
    }
  }

  static IconData? resolvePersonIcon(String value) {
    return switch (value.trim().toLowerCase()) {
      'person_1' => Icons.face_rounded,
      'person_2' => Icons.face_2_rounded,
      'person_3' => Icons.face_3_rounded,
      'person_4' => Icons.face_6_rounded,
      _ => null,
    };
  }

  static AvatarColorOption _resolveColor(String value) {
    final lower = value.trim().toLowerCase();
    if (lower.endsWith('_amber') ||
        lower == 'amber' ||
        lower == 'person_2') {
      return kAvatarColors[1];
    }
    if (lower.endsWith('_neutral') ||
        lower == 'neutral' ||
        lower == 'person_3') {
      return kAvatarColors[2];
    }
    return kAvatarColors[0];
  }

  String _initialText() {
    if (resolvePersonIcon(avatar) != null) return '';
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
    final photoBytes = decodePhotoBytes(avatar);
    if (photoBytes != null) {
      return Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.parentSurfaceSubtle,
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.memory(
          photoBytes,
          width: size,
          height: size,
          fit: BoxFit.cover,
          gaplessPlayback: true,
        ),
      );
    }

    final palette = _resolveColor(avatar);
    final bg = backgroundColor ?? palette.bg;
    final fg = foregroundColor ?? palette.fg;
    final personIcon = resolvePersonIcon(avatar);
    final initial = _initialText();

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: personIcon != null
          ? Icon(
              personIcon,
              size: size * 0.56,
              color: fg,
            )
          : initial.isNotEmpty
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
