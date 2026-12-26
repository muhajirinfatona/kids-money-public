import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Semantic color tokens aligned with the Money Me Figma Design System.
class AppColors {
  // Brand & Semantic (Money Me Primary/1 & Secondary/1/1)
  static const brandPrimary = Color(0xFF1073F5);
  static const brandPrimaryBright = Color(0xFF2B88FF);
  static const brandPrimarySoft = Color(0xFFD5E7FE);
  static const brandAccent = Color(0xFFD97706);
  static const brandAccentSoft = Color(0xFFFEF3C7);

  static const success = Color(0xFF15803D);
  static const successBg = Color(0xFFDCFCE7);
  static const warning = Color(0xFFB45309);
  static const warningBg = Color(0xFFFEF3C7);
  static const danger = Color(0xFFDC2626);
  static const dangerBg = Color(0xFFFEE2E2);

  // Parent Mode Neutrals (Figma Neutral/1, Neutral/3, Neutral/5, Neutral/8)
  static const parentBg = Color(0xFFF3F5F7);
  static const parentBgGradientEnd = Color(0xFFE0ECF8);
  static const parentSurface = Color(0xFFFFFFFF);
  static const parentSurfaceSubtle = Color(0xFFF3F5F7);
  static const parentBorder = Color(0xFFE7EBEE);
  static const parentTextPrimary = Color(0xFF121718);
  static const parentTextSecondary = Color(0xFF475569);
  static const parentTextMuted = Color(0xFF8C969A);

  // Child Mode Neutrals & Gradient
  static const childBg = Color(0xFFF3F5F7);
  static const childHeaderStart = Color(0xFF1073F5);
  static const childHeaderEnd = Color(0xFF0A58CA);
  static const childCard = Color(0xFFFFFFFF);
  static const childTextPrimary = Color(0xFF121718);
  static const childTextSecondary = Color(0xFF475569);

  // Harmonious 3-Color System:
  // 1. Primary Royal Blue (#1073F5 / #D5E7FE) -> Brand & Tabungan
  // 2. Emerald Mint (#059669 / #D1FAE5) -> Growth & Berbagi
  // 3. Warm Amber (#D97706 / #FEF3C7) -> Jajan & Highlights
  static const spendBg = Color(0xFFFEF3C7);
  static const spendBorder = Color(0xFFFCD34D);
  static const spendFg = Color(0xFFB45309);
  static const spendBar = Color(0xFFD97706);

  static const saveBg = Color(0xFFD5E7FE);
  static const saveBorder = Color(0xFF93C5FD);
  static const saveFg = Color(0xFF1073F5);
  static const saveBar = Color(0xFF1073F5);

  static const shareBg = Color(0xFFD1FAE5);
  static const shareBorder = Color(0xFF6EE7B7);
  static const shareFg = Color(0xFF047857);
  static const shareBar = Color(0xFF059669);
}

/// Shared text styles with Inter typography and tabular figures for Rupiah.
class AppTextStyles {
  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];
  static const List<FontFeature> tabularFigures = tabular;

  static const displayHero = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    height: 1.15,
    letterSpacing: -0.5,
    color: AppColors.parentTextPrimary,
    fontFeatures: tabular,
  );

  static const amountHero = displayHero;

  static const screenTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.25,
    letterSpacing: -0.3,
    color: AppColors.parentTextPrimary,
  );

  static const headingMedium = screenTitle;

  static const sectionTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: -0.2,
    color: AppColors.parentTextPrimary,
  );

  static const title = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.35,
    color: AppColors.parentTextPrimary,
  );

  static const body = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.parentTextPrimary,
  );

  static const caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: AppColors.parentTextSecondary,
  );

  static const labelPill = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    height: 1.2,
    color: AppColors.parentTextSecondary,
  );

  static const amountLarge = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.5,
    fontFeatures: tabular,
  );

  static const amountMedium = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    fontFeatures: tabular,
  );

  static const amountSmall = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    fontFeatures: tabular,
  );
}

class AppTheme {
  static ThemeData parentLight() {
    final base = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.parentBg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.brandPrimary,
        primary: AppColors.brandPrimary,
        secondary: AppColors.brandPrimaryBright,
        surface: AppColors.parentSurface,
        error: AppColors.danger,
      ),
    );

    return base.copyWith(
      textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(
        bodyColor: AppColors.parentTextPrimary,
        displayColor: AppColors.parentTextPrimary,
      ),
      cardTheme: CardThemeData(
        color: AppColors.parentSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.parentBorder),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.brandPrimary,
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.parentTextPrimary,
          backgroundColor: AppColors.parentSurface,
          minimumSize: const Size(48, 48),
          side: const BorderSide(color: AppColors.parentBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.parentSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.parentBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.parentBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.brandPrimary,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.parentBorder,
        thickness: 1,
      ),
    );
  }

  static ThemeData childLight() {
    final parent = parentLight();
    return parent.copyWith(
      scaffoldBackgroundColor: AppColors.childBg,
      textTheme: GoogleFonts.interTextTheme(parent.textTheme).apply(
        bodyColor: AppColors.childTextPrimary,
        displayColor: AppColors.childTextPrimary,
      ),
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.brandPrimary,
        primary: AppColors.brandPrimary,
        secondary: AppColors.brandAccent,
        surface: AppColors.childCard,
        error: AppColors.danger,
      ),
    );
  }
}
