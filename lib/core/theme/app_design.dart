import 'package:flutter/material.dart';
import 'package:phum_kasikors/color/color.dart';
import 'package:phum_kasikors/core/theme/app_spacing.dart';

/// Unified Design System for Phum Kasikor
/// Used by both Customer and Farmer interfaces
abstract final class PKDesign {
  PKDesign._();

  // ============================================================
  // COLORS - Using the existing AppColors
  // ============================================================
  static const Color primary = AppColors.primary;
  static const Color primaryDark = AppColors.primaryDark;
  static const Color primaryLight = AppColors.primaryLight;
  static const Color secondary = AppColors.secondary;
  static const Color secondaryLight = AppColors.secondaryLight;
  static const Color accentOrange = AppColors.accentOrange;
  static const Color success = AppColors.success;
  static const Color warning = AppColors.warning;
  static const Color error = AppColors.error;
  static const Color info = AppColors.info;

  static const Color background = AppColors.background;
  static const Color surface = AppColors.surface;
  static const Color surfaceMuted = AppColors.surfaceMuted;
  static const Color border = AppColors.border;
  static const Color borderStrong = AppColors.borderStrong;
  static const Color divider = AppColors.divider;

  static const Color textPrimary = AppColors.textPrimary;
  static const Color textSecondary = AppColors.textSecondary;
  static const Color textHint = AppColors.textHint;
  static const Color textOnPrimary = AppColors.textOnPrimary;
  static const Color textOnSecondary = AppColors.primaryDark;

  static const Color star = AppColors.star;

  // Gradients
  static const LinearGradient primaryGradient = AppColors.heroGradient;
  static const LinearGradient goldGradient = AppColors.goldGradient;

  // ============================================================
  // SPACING - Using existing Insets
  // ============================================================
  static const double xs = Insets.xs;
  static const double sm = Insets.sm;
  static const double md = Insets.md;
  static const double lg = Insets.lg;
  static const double xl = Insets.xl;
  static const double xxl = Insets.xxl;
  static const double xxxl = Insets.xxxl;

  static const EdgeInsets pagePadding = Insets.symmetricLg;
  static const EdgeInsets cardPadding = Insets.allMd;
  static const EdgeInsets screenPadding = EdgeInsets.fromLTRB(20, 16, 20, 20);

  // ============================================================
  // BORDER RADIUS - Using existing Radii
  // ============================================================
  static const double radiusXs = Radii.xs;
  static const double radiusSm = Radii.sm;
  static const double radiusMd = Radii.md;
  static const double radiusLg = Radii.lg;
  static const double radiusXl = Radii.xl;
  static const double radiusXxl = Radii.xxl;
  static const double radiusRound = Radii.round;

  static const BorderRadius cardRadius = Radii.allLg;
  static const BorderRadius cardRadiusXl = Radii.allXl;
  static const BorderRadius buttonRadius = Radii.allMd;
  static const BorderRadius inputRadius = Radii.allMd;
  static const BorderRadius pillRadius = Radii.allRound;

  // ============================================================
  // SHADOWS
  // ============================================================
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color(0x0A000000),
      blurRadius: 12,
      offset: Offset(0, 4),
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> cardShadowElevated = [
    BoxShadow(
      color: Color(0x14000000),
      blurRadius: 24,
      offset: Offset(0, 8),
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> buttonShadow = [
    BoxShadow(
      color: Color(0x1F16A34A),
      blurRadius: 12,
      offset: Offset(0, 4),
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> bottomNavShadow = [
    BoxShadow(color: Color(0x1A165B23), blurRadius: 24, offset: Offset(0, 8)),
  ];

  // ============================================================
  // TYPOGRAPHY
  // ============================================================
  static const String fontFamily = 'KantumruyPro';

  static const TextStyle displayLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w800,
    height: 1.15,
    color: textPrimary,
    letterSpacing: -0.5,
  );

  static const TextStyle displayMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.15,
    color: textPrimary,
    letterSpacing: -0.3,
  );

  static const TextStyle headlineLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: textPrimary,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: textPrimary,
  );

  static const TextStyle headlineSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: textPrimary,
  );

  static const TextStyle titleLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.3,
    color: textPrimary,
  );

  static const TextStyle titleMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: textPrimary,
  );

  static const TextStyle titleSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: textPrimary,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: textPrimary,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: textPrimary,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: textSecondary,
  );

  static const TextStyle labelLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: textPrimary,
  );

  static const TextStyle labelMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: textPrimary,
  );

  static const TextStyle labelSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: textSecondary,
  );

  static const TextStyle buttonText = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: textOnPrimary,
  );

  static const TextStyle buttonTextSecondary = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: primary,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    height: 1.3,
    color: textHint,
  );

  static const TextStyle overline = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: 0.8,
    color: textPrimary,
  );

  // ============================================================
  // DECORATIONS
  // ============================================================
  static BoxDecoration cardDecoration({
    Color? color,
    double radius = radiusLg,
    List<BoxShadow>? shadows,
    Border? border,
  }) {
    return BoxDecoration(
      color: color ?? surface,
      borderRadius: BorderRadius.circular(radius),
      border: border ?? Border.all(color: PKDesign.border),
      boxShadow: shadows ?? cardShadow,
    );
  }

  static BoxDecoration cardDecorationElevated({
    Color? color,
    double radius = radiusLg,
  }) {
    return BoxDecoration(
      color: color ?? surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: border),
      boxShadow: cardShadowElevated,
    );
  }

  static BoxDecoration inputDecoration({
    Color? fillColor,
    double radius = radiusMd,
    Color? borderColor,
    Color? focusColor,
  }) {
    return BoxDecoration(
      color: fillColor ?? surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor ?? border),
    );
  }

  static BoxDecoration inputDecorationFocused({
    Color? fillColor,
    double radius = radiusMd,
  }) {
    return BoxDecoration(
      color: fillColor ?? surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: primary, width: 1.5),
    );
  }

  static BoxDecoration buttonDecoration({
    Color? color,
    double radius = radiusMd,
    List<BoxShadow>? shadows,
  }) {
    return BoxDecoration(
      color: color ?? primary,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: shadows ?? buttonShadow,
    );
  }

  static BoxDecoration buttonDecorationOutlined({
    Color? color,
    double radius = radiusMd,
    Color? borderColor,
  }) {
    return BoxDecoration(
      color: color ?? surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor ?? primary, width: 1.5),
    );
  }

  static BoxDecoration chipDecoration({
    Color? color,
    double radius = radiusRound,
    Color? borderColor,
  }) {
    return BoxDecoration(
      color: color ?? primaryLight,
      borderRadius: BorderRadius.circular(radius),
      border: borderColor != null ? Border.all(color: borderColor) : null,
    );
  }

  static BoxDecoration badgeDecoration({
    required Color color,
    double radius = radiusRound,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
    );
  }

  static BoxDecoration gradientDecoration({
    required LinearGradient gradient,
    double radius = radiusXl,
  }) {
    return BoxDecoration(
      gradient: gradient,
      borderRadius: BorderRadius.circular(radius),
    );
  }

  static RoundedRectangleBorder buttonShape({double radius = radiusMd}) {
    return RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));
  }

  // ============================================================
  // ANIMATIONS
  // ============================================================
  static const Duration fastAnimation = Duration(milliseconds: 150);
  static const Duration normalAnimation = Duration(milliseconds: 250);
  static const Duration slowAnimation = Duration(milliseconds: 350);

  static const Curve standardCurve = Curves.easeOutCubic;
  static const Curve emphasizedCurve = Curves.easeInOutCubic;
  static const Curve springCurve = Curves.elasticOut;

  // ============================================================
  // ICON SIZES
  // ============================================================
  static const double iconXs = 14;
  static const double iconSm = 16;
  static const double iconMd = 20;
  static const double iconLg = 24;
  static const double iconXl = 28;
  static const double iconXxl = 32;
  static const double iconXxxl = 40;

  // ============================================================
  // COMPONENT SIZES
  // ============================================================
  static const double buttonHeight = 52;
  static const double buttonHeightSm = 40;
  static const double inputHeight = 52;
  static const double chipHeight = 32;
  static const double avatarSm = 32;
  static const double avatarMd = 48;
  static const double avatarLg = 64;
  static const double avatarXl = 80;
  static const double avatarXxl = 104;
}

// ============================================================
// EXTENSION FOR CONTEXT-BASED ACCESS
// ============================================================
extension PKDesignContext on BuildContext {
  // PKDesign is all static, access directly via PKDesign.primary, etc.
  // This extension exists for potential future instance-based design tokens
}
