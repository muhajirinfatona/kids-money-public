import 'package:flutter/material.dart';

/// Design tokens for Kids Money (Parent & Child modes).
class AppColors {
  AppColors._();

  // Brand
  static const brandPrimary = Color(0xFF0F766E);
  static const brandPrimaryBright = Color(0xFF10B981);
  static const brandPrimarySoft = Color(0xFFCCFBF1);
  static const brandAccent = Color(0xFFD97706);
  static const brandAccentSoft = Color(0xFFFEF3C7);

  // Semantic
  static const success = Color(0xFF15803D);
  static const successBg = Color(0xFFDCFCE7);
  static const warning = Color(0xFFB45309);
  static const warningBg = Color(0xFFFEF3C7);
  static const danger = Color(0xFFDC2626);
  static const dangerBg = Color(0xFFFEE2E2);

  // Parent Mode Neutrals
  static const parentBg = Color(0xFFF6F8F7);
  static const parentSurface = Color(0xFFFFFFFF);
  static const parentSurfaceSubtle = Color(0xFFF1F5F3);
  static const parentBorder = Color(0xFFE2E8E5);
  static const parentTextPrimary = Color(0xFF0F172A);
  static const parentTextSecondary = Color(0xFF475569);
  static const parentTextMuted = Color(0xFF64748B);

  // Child Mode Neutrals
  static const childBg = Color(0xFFF7FAF8);
  static const childHeaderStart = Color(0xFF0F766E);
  static const childHeaderEnd = Color(0xFF059669);
  static const childCard = Color(0xFFFFFFFF);
  static const childTextPrimary = Color(0xFF132A23);
  static const childTextSecondary = Color(0xFF4B635B);

  // 3-Wallet Semantic Colors
  // Jajan (spend)
  static const spendBg = Color(0xFFFFF7ED);
  static const spendBorder = Color(0xFFFDBA74);
  static const spendFg = Color(0xFF9A3412);
  static const spendBar = Color(0xFFF97316);

  // Tabungan (save)
  static const saveBg = Color(0xFFEFF6FF);
  static const saveBorder = Color(0xFF93C5FD);
  static const saveFg = Color(0xFF1E40AF);
  static const saveBar = Color(0xFF3B82F6);

  // Berbagi (share)
  static const shareBg = Color(0xFFFDF2F8);
  static const shareBorder = Color(0xFFF9A8D4);
  static const shareFg = Color(0xFF9D174D);
  static const shareBar = Color(0xFFEC4899);
}

/// Typography helpers including tabular figures for Rupiah amounts.
class AppTextStyles {
  AppTextStyles._();

  static const tabularFigures = <FontFeature>[FontFeature.tabularFigures()];

  static TextStyle withTabularFigures(TextStyle style) =>
      style.copyWith(fontFeatures: tabularFigures);

  static const headingLarge = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.parentTextPrimary,
    letterSpacing: -0.3,
  );

  static const headingMedium = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.parentTextPrimary,
    letterSpacing: -0.2,
  );

  static const title = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: AppColors.parentTextPrimary,
  );

  static const body = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.parentTextSecondary,
  );

  static const caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.parentTextMuted,
  );

  static const amountHero = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    fontFeatures: tabularFigures,
  );

  static const amountLarge = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
    fontFeatures: tabularFigures,
  );

  static const amountMedium = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    fontFeatures: tabularFigures,
  );

  static const amountSmall = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    fontFeatures: tabularFigures,
  );
}

/// Material 3 ThemeData configurations for Parent and Child experiences.
class AppTheme {
  AppTheme._();

  static ThemeData parentLight() => _buildTheme(
        scaffoldBg: AppColors.parentBg,
        cardBg: AppColors.parentSurface,
        textPrimary: AppColors.parentTextPrimary,
        textSecondary: AppColors.parentTextSecondary,
      );

  static ThemeData childLight() => _buildTheme(
        scaffoldBg: AppColors.childBg,
        cardBg: AppColors.childCard,
        textPrimary: AppColors.childTextPrimary,
        textSecondary: AppColors.childTextSecondary,
      );

  static ThemeData _buildTheme({
    required Color scaffoldBg,
    required Color cardBg,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.brandPrimary,
      primary: AppColors.brandPrimary,
      secondary: AppColors.brandPrimaryBright,
      tertiary: AppColors.brandAccent,
      surface: cardBg,
      error: AppColors.danger,
    );

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.parentBorder),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBg,
      appBarTheme: AppBarTheme(
        backgroundColor: cardBg,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardBg,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.parentBorder),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: buttonShape,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: buttonShape,
          side: const BorderSide(color: AppColors.parentBorder),
          foregroundColor: textPrimary,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: buttonShape,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.parentSurfaceSubtle,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.brandPrimary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
        ),
        labelStyle: TextStyle(color: textSecondary, fontSize: 14),
        hintStyle: const TextStyle(color: AppColors.parentTextMuted, fontSize: 14),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.parentBorder,
        thickness: 1,
        space: 1,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.parentSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
    );
  }
}
