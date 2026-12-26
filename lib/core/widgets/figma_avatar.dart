import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/app_theme.dart';

class FigmaAvatarOption {
  const FigmaAvatarOption({
    required this.id,
    required this.label,
    required this.assetPath,
  });

  final String id;
  final String label;
  final String assetPath;
}

/// 9 avatar hewan ilustrasi dari Figma Money Me UI Kit.
const kFigmaAvatars = <FigmaAvatarOption>[
  FigmaAvatarOption(
    id: 'cat',
    label: 'Kucing',
    assetPath: 'assets/figma/avatar_cat.svg',
  ),
  FigmaAvatarOption(
    id: 'dog',
    label: 'Anjing',
    assetPath: 'assets/figma/avatar_dog.svg',
  ),
  FigmaAvatarOption(
    id: 'monkey',
    label: 'Monyet',
    assetPath: 'assets/figma/avatar_monkey.svg',
  ),
  FigmaAvatarOption(
    id: 'bear',
    label: 'Beruang',
    assetPath: 'assets/figma/avatar_bear.svg',
  ),
  FigmaAvatarOption(
    id: 'elephant',
    label: 'Gajah',
    assetPath: 'assets/figma/avatar_elephant.svg',
  ),
  FigmaAvatarOption(
    id: 'walrus',
    label: 'Walrus',
    assetPath: 'assets/figma/avatar_walrus.svg',
  ),
  FigmaAvatarOption(
    id: 'tiger',
    label: 'Harimau',
    assetPath: 'assets/figma/avatar_tiger.svg',
  ),
  FigmaAvatarOption(
    id: 'fox',
    label: 'Rubah',
    assetPath: 'assets/figma/avatar_fox.svg',
  ),
  FigmaAvatarOption(
    id: 'duck',
    label: 'Bebek',
    assetPath: 'assets/figma/avatar_duck.svg',
  ),
];

/// Widget avatar lingkaran `#D5E7FE` dengan ilustrasi vektor dari Figma.
class FigmaAvatar extends StatelessWidget {
  const FigmaAvatar({
    required this.avatar,
    this.size = 44,
    this.backgroundColor = AppColors.brandPrimarySoft,
    super.key,
  });

  final String avatar;
  final double size;
  final Color backgroundColor;

  static String? resolveAsset(String value) {
    final key = value.trim().toLowerCase();
    for (final opt in kFigmaAvatars) {
      if (key == opt.id || key == 'avatar_${opt.id}') {
        return opt.assetPath;
      }
    }
    // Pemetaan fallback untuk data lama berbasis emoji.
    return switch (value) {
      '🧑🏻' || '👦🏻' => 'assets/figma/avatar_cat.svg',
      '👧🏻' => 'assets/figma/avatar_duck.svg',
      '👨🏻' => 'assets/figma/avatar_fox.svg',
      '👩🏻' => 'assets/figma/avatar_bear.svg',
      '🧒🏻' => 'assets/figma/avatar_monkey.svg',
      '🦁' => 'assets/figma/avatar_tiger.svg',
      '🐼' => 'assets/figma/avatar_bear.svg',
      '🐰' => 'assets/figma/avatar_dog.svg',
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final asset = resolveAsset(avatar);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
      ),
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.all(size * 0.14),
      child: asset != null
          ? SvgPicture.asset(
              asset,
              fit: BoxFit.contain,
            )
          : Center(
              child: Text(
                avatar.isEmpty ? '🙂' : avatar,
                style: TextStyle(fontSize: size * 0.48),
              ),
            ),
    );
  }
}
