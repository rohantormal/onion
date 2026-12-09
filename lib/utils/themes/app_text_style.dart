import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Centralized typography system for OnionCare AI application.
/// Provides consistent font sizing, weights, line heights, letter spacing,
/// and fallback support for Marathi (मराठी) and Hindi (हिंदी) scripts.
class AppTextStyle {
  AppTextStyle._();

  // Primary font family and fallbacks for Devanagari scripts
  static const String fontFamily = "DM Sans";
  static const List<String> devanagariFallback = [
    'Noto Sans Devanagari',
    'Mangal',
    'Nirmala UI',
    'Roboto',
    'sans-serif',
  ];

  // Helper factory for base TextStyle
  static TextStyle _base({
    required double fontSize,
    required FontWeight fontWeight,
    Color color = AppColors.textPrimary,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontFamilyFallback: devanagariFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  // ==========================================
  // 1. Large Headings & Display
  // ==========================================
  static TextStyle displayLarge = _base(
    fontSize: 30.0,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    height: 1.25,
    letterSpacing: -0.5,
  );

  static TextStyle displayMedium = _base(
    fontSize: 26.0,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.25,
    letterSpacing: -0.25,
  );

  static TextStyle headlineLarge = _base(
    fontSize: 22.0,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.3,
  );

  static TextStyle headlineMedium = _base(
    fontSize: 18.0,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.3,
  );

  // ==========================================
  // 2. Screen Titles & App Bar
  // ==========================================
  static TextStyle screenTitle = _base(
    fontSize: 20.0,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.3,
    letterSpacing: 0.15,
  );

  static TextStyle appBarTitle = _base(
    fontSize: 18.0,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.3,
  );

  // ==========================================
  // 3. Section Headings
  // ==========================================
  static TextStyle sectionHeading = _base(
    fontSize: 16.0,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.35,
  );

  static TextStyle sectionTitle = sectionHeading;

  // ==========================================
  // 4. Card Titles
  // ==========================================
  static TextStyle cardTitle = _base(
    fontSize: 15.0,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.35,
  );

  static TextStyle cardHeading = cardTitle;

  // ==========================================
  // 5. Body Text
  // ==========================================
  static TextStyle bodyLarge = _base(
    fontSize: 16.0,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.45,
  );

  static TextStyle bodyMedium = _base(
    fontSize: 14.0,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.45,
  );

  static TextStyle bodySmall = _base(
    fontSize: 12.0,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.4,
  );

  // ==========================================
  // 6. Secondary and Descriptive Text
  // ==========================================
  static TextStyle secondaryText = _base(
    fontSize: 13.0,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.4,
  );

  static TextStyle descriptionText = _base(
    fontSize: 14.0,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.45,
  );

  // ==========================================
  // 7. Captions, Labels & Badges
  // ==========================================
  static TextStyle caption = _base(
    fontSize: 11.0,
    fontWeight: FontWeight.w500,
    color: AppColors.textTertiary,
    height: 1.3,
  );

  static TextStyle badge = _base(
    fontSize: 11.0,
    fontWeight: FontWeight.w600,
    color: AppColors.whiteColor,
    height: 1.2,
    letterSpacing: 0.2,
  );

  static TextStyle labelSmall = _base(
    fontSize: 11.0,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    height: 1.3,
  );

  // ==========================================
  // 8. Button Labels
  // ==========================================
  static TextStyle buttonLarge = _base(
    fontSize: 16.0,
    fontWeight: FontWeight.w700,
    color: AppColors.whiteColor,
    height: 1.3,
    letterSpacing: 0.2,
  );

  static TextStyle buttonMedium = _base(
    fontSize: 14.0,
    fontWeight: FontWeight.w600,
    color: AppColors.whiteColor,
    height: 1.3,
    letterSpacing: 0.15,
  );

  static TextStyle buttonSmall = _base(
    fontSize: 12.0,
    fontWeight: FontWeight.w600,
    color: AppColors.whiteColor,
    height: 1.25,
    letterSpacing: 0.1,
  );

  static TextStyle buttonText = buttonMedium;

  // ==========================================
  // 9. Form Labels & Input Text
  // ==========================================
  static TextStyle formLabel = _base(
    fontSize: 14.0,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.35,
  );

  static TextStyle labelMedium = formLabel;

  static TextStyle inputText = _base(
    fontSize: 14.0,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  static TextStyle inputHint = _base(
    fontSize: 14.0,
    fontWeight: FontWeight.w400,
    color: AppColors.hintTextColor,
    height: 1.4,
  );

  static TextStyle hintStyle = inputHint;

  // ==========================================
  // 10. Error and Status Messages
  // ==========================================
  static TextStyle errorMessage = _base(
    fontSize: 12.0,
    fontWeight: FontWeight.w500,
    color: AppColors.errorToastBgColor1,
    height: 1.3,
  );

  static TextStyle errorText = errorMessage;

  static TextStyle statusSuccess = _base(
    fontSize: 12.0,
    fontWeight: FontWeight.w600,
    color: AppColors.success,
    height: 1.3,
  );

  static TextStyle statusWarning = _base(
    fontSize: 12.0,
    fontWeight: FontWeight.w600,
    color: AppColors.warning,
    height: 1.3,
  );

  static TextStyle statusInfo = _base(
    fontSize: 12.0,
    fontWeight: FontWeight.w600,
    color: AppColors.info,
    height: 1.3,
  );

  // ==========================================
  // Legacy Backward-Compatible Styles
  // ==========================================
  static TextStyle regularTextStyle = _base(
    fontSize: 14.0,
    fontWeight: FontWeight.w400,
  );

  static TextStyle veryLargeHeader = _base(
    fontSize: 24.0,
    fontWeight: FontWeight.w700,
    color: AppColors.blackColor,
  );

  static TextStyle largeHeader = _base(
    fontSize: 18.0,
    fontWeight: FontWeight.w700,
    color: AppColors.blackColor,
  );

  static TextStyle mediumHeader = _base(
    fontSize: 14.0,
    fontWeight: FontWeight.w600,
    color: AppColors.blackColor,
  );

  static TextStyle smallHeader = _base(
    fontSize: 14.0,
    fontWeight: FontWeight.w700,
    color: AppColors.blackColor,
  );

  static TextStyle largeNormalText = _base(
    fontSize: 16.0,
    fontWeight: FontWeight.w500,
    color: AppColors.blackColor,
  );

  static TextStyle mediumNormalText = _base(
    fontSize: 14.0,
    fontWeight: FontWeight.w500,
    color: AppColors.blackColor,
  );

  static TextStyle smallNormalText = _base(
    fontSize: 12.0,
    fontWeight: FontWeight.w500,
    color: AppColors.blackColor,
  );

  // ==========================================
  // Material 3 TextTheme Integration
  // ==========================================
  static TextTheme get textTheme => TextTheme(
        displayLarge: displayLarge,
        displayMedium: displayMedium,
        displaySmall: headlineLarge,
        headlineLarge: headlineLarge,
        headlineMedium: headlineMedium,
        headlineSmall: screenTitle,
        titleLarge: screenTitle,
        titleMedium: sectionHeading,
        titleSmall: cardTitle,
        bodyLarge: bodyLarge,
        bodyMedium: bodyMedium,
        bodySmall: bodySmall,
        labelLarge: buttonLarge,
        labelMedium: formLabel,
        labelSmall: labelSmall,
      );
}

/// Extension methods for quick, fluent modification of AppTextStyle instances.
extension AppTextStyleExtension on TextStyle {
  TextStyle withColor(Color color) => copyWith(color: color);
  TextStyle withSize(double size) => copyWith(fontSize: size);
  TextStyle get bold => copyWith(fontWeight: FontWeight.w700);
  TextStyle get semiBold => copyWith(fontWeight: FontWeight.w600);
  TextStyle get medium => copyWith(fontWeight: FontWeight.w500);
  TextStyle get regular => copyWith(fontWeight: FontWeight.w400);
  TextStyle withLetterSpacing(double spacing) => copyWith(letterSpacing: spacing);
  TextStyle withHeight(double height) => copyWith(height: height);
}
