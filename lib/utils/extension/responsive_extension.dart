import 'package:flutter/material.dart';
import '../responsive/responsive_helper.dart';

/// Extension on [BuildContext] for clean and ergonomic responsive UI access.
extension ResponsiveContextExtension on BuildContext {
  /// Screen width via [MediaQuery.sizeOf].
  double get screenWidth => MediaQuery.sizeOf(this).width;

  /// Screen height via [MediaQuery.sizeOf].
  double get screenHeight => MediaQuery.sizeOf(this).height;

  /// System text scaler.
  TextScaler get textScaler => MediaQuery.textScalerOf(this);

  /// True if device width is smaller than 360dp.
  bool get isSmallScreen => screenWidth < ResponsiveHelper.smallBreakpoint;

  /// True if device width is between 360dp and 599dp.
  bool get isMediumScreen =>
      screenWidth >= ResponsiveHelper.smallBreakpoint &&
      screenWidth < ResponsiveHelper.mediumBreakpoint;

  /// True if device width is 600dp or larger.
  bool get isLargeScreen => screenWidth >= ResponsiveHelper.mediumBreakpoint;

  /// Device screen classification.
  DeviceScreenType get screenType => ResponsiveHelper.getDeviceType(this);

  /// Responsive horizontal padding: 12dp on small, 16dp on medium, 24dp on large.
  double get responsiveHorizontalPadding =>
      ResponsiveHelper.horizontalPadding(this);

  /// Responsive vertical padding: 10dp on small, 14dp on medium, 20dp on large.
  double get responsiveVerticalPadding =>
      ResponsiveHelper.verticalPadding(this);

  /// Resolve value by screen size.
  T responsiveValue<T>({
    required T small,
    T? medium,
    required T large,
  }) =>
      ResponsiveHelper.value(
        this,
        small: small,
        medium: medium,
        large: large,
      );

  /// Responsive card border radius.
  double get responsiveCardRadius => ResponsiveHelper.cardRadius(this);

  /// Max card width (clamped on large screens).
  double get maxCardWidth => ResponsiveHelper.maxCardWidth(this);
}
