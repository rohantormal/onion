import 'package:flutter/material.dart';

/// Centralized application color palette for OnionCare AI.
/// Defines semantic, brand, and layout colors used across all screens.
class AppColors {
  AppColors._();

  // Basic colors
  static const Color transparent = Colors.transparent;
  static const Color blackColor = Color(0xFF111827);
  static const Color whiteColor = Color(0xFFFFFFFF);
  static const Color white = Colors.white;

  // OnionCare AI Brand Colors
  static const Color primary = Color(0xFF1B5E20); // Deep agricultural green
  static const Color primaryLight = Color(0xFF4CAF50); // Vibrant leaf green
  static const Color primaryContainer = Color(0xFFE8F5E9); // Light green container
  static const Color primaryDark = Color(0xFF0A3D10); // Forest green

  // Onion bulb accent colors (Burgundy / Purple onion shades)
  static const Color onionPurple = Color(0xFF7B1FA2);
  static const Color onionPurpleLight = Color(0xFFF3E5F5);
  static const Color onionRed = Color(0xFF880E4F);
  static const Color onionRedLight = Color(0xFFFCE4EC);

  // Harvest / Market Accent
  static const Color secondary = Color(0xFFE65100); // Harvest orange/amber
  static const Color secondaryLight = Color(0xFFFFF3E0);
  static const Color orange = Color(0xFFFF5722);

  // Background and Surface
  static const Color background = Color(0xFFF6F8F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color containerBg = Color(0xFFFFFFFF);
  static const Color containerBorder = Color(0xFFE0E7DE);
  static const Color dividerColor = Color(0xFFE5E7EB);
  static const Color lightGrey = Color(0xFFE5E7EB);
  static const Color textFieldGrey = Color(0xFFF3F4F6);

  // Typography Colors
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF4B5563);
  static const Color textTertiary = Color(0xFF9CA3AF);
  static const Color hintTextColor = Color(0xFF9CA3AF);
  static const Color hintText = Color(0xFF9CA3AF);
  static const Color subtitle = Color(0xFF6B7280);

  // Semantic Status Colors
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFED6C02);
  static const Color error = Color(0xFFD32F2F);
  static const Color info = Color(0xFF0288D1);

  // Toast and Alert Notification Colors
  static const Color successToastBgColor1 = Color(0xFF00B578);
  static const Color errorToastBgColor1 = Color(0xFFFF3141);
  static const Color warningToastBgColor = Color(0xFFFF8F1F);
  static const Color messageToastBgColor = Color(0xFF1677FF);

  static const Color successBubbleColor = Color(0xFF06704C);
  static const Color errorBubbleColor = Color(0xFFC80313);
  static const Color warningBubbleColor = Color(0xFFD66B00);
  static const Color messageBubbleColor = Color(0xFF0251C1);

  // Gradients
  static const Color gradientStart = Color(0xFF1B5E20);
  static const Color gradientEnd = Color(0xFF388E3C);
  static const Color onionGradientStart = Color(0xFF7B1FA2);
  static const Color onionGradientEnd = Color(0xFFC2185B);

  // Shadows
  static const Color shadowColor = Color(0x0C000000);
  static Color circleAvatarShadow = Colors.black.withValues(alpha: 0.05);
  static const Color circleAvatarBg = Color(0xFFFFFFFF);
}

/// Alias for AppColors to satisfy strict AppColor architectural requirements.
typedef AppColor = AppColors;
