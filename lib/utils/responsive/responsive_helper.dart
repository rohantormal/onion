import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Screen classification based on screen width.
enum DeviceScreenType {
  small, // < 360dp (Compact / budget Android devices)
  medium, // 360dp - 599dp (Standard Android smartphones)
  large, // >= 600dp (Foldables, tablets, large devices)
}

/// Centralized responsive layout helper for OnionCare AI.
/// Uses Flutter's MediaQuery and LayoutBuilder properly to adapt UI across device sizes.
class ResponsiveHelper {
  ResponsiveHelper._();

  // Screen Width Breakpoints
  static const double smallBreakpoint = 360.0;
  static const double mediumBreakpoint = 600.0;
  static const double largeBreakpoint = 900.0;

  /// Retrieves screen width via modern [MediaQuery.sizeOf].
  static double width(BuildContext context) => MediaQuery.sizeOf(context).width;

  /// Retrieves screen height via modern [MediaQuery.sizeOf].
  static double height(BuildContext context) => MediaQuery.sizeOf(context).height;

  /// Retrieves device pixel ratio.
  static double devicePixelRatio(BuildContext context) =>
      MediaQuery.devicePixelRatioOf(context);

  /// Retrieves text scaler for accessibility awareness.
  static TextScaler textScaler(BuildContext context) =>
      MediaQuery.textScalerOf(context);

  /// Resolves current device screen type.
  static DeviceScreenType getDeviceType(BuildContext context) {
    final screenWidth = width(context);
    if (screenWidth < smallBreakpoint) {
      return DeviceScreenType.small;
    } else if (screenWidth < mediumBreakpoint) {
      return DeviceScreenType.medium;
    } else {
      return DeviceScreenType.large;
    }
  }

  /// True if device width is less than 360dp.
  static bool isSmall(BuildContext context) => width(context) < smallBreakpoint;

  /// True if device width is between 360dp and 599dp.
  static bool isMedium(BuildContext context) {
    final w = width(context);
    return w >= smallBreakpoint && w < mediumBreakpoint;
  }

  /// True if device width is 600dp or larger.
  static bool isLarge(BuildContext context) => width(context) >= mediumBreakpoint;

  /// Adapt horizontal padding based on screen space:
  /// - Small (<360dp): 12.0
  /// - Medium (360-599dp): 16.0
  /// - Large (>=600dp): 24.0
  static double horizontalPadding(BuildContext context) {
    final screenWidth = width(context);
    if (screenWidth < smallBreakpoint) {
      return 12.0;
    } else if (screenWidth < mediumBreakpoint) {
      return 16.0;
    } else {
      return 24.0;
    }
  }

  /// Adapt vertical padding based on screen space.
  static double verticalPadding(BuildContext context) {
    final screenWidth = width(context);
    if (screenWidth < smallBreakpoint) {
      return 10.0;
    } else if (screenWidth < mediumBreakpoint) {
      return 14.0;
    } else {
      return 20.0;
    }
  }

  /// Adapt grid column count:
  /// e.g. 2 columns on small/medium, 3 or 4 on large/tablet.
  static int gridColumns(
    BuildContext context, {
    int small = 2,
    int medium = 2,
    int large = 4,
  }) {
    final screenWidth = width(context);
    if (screenWidth < smallBreakpoint) {
      return small;
    } else if (screenWidth < mediumBreakpoint) {
      return medium;
    } else {
      return large;
    }
  }

  /// Returns responsive value based on screen type.
  static T value<T>(
    BuildContext context, {
    required T small,
    T? medium,
    required T large,
  }) {
    final screenWidth = width(context);
    if (screenWidth < smallBreakpoint) {
      return small;
    } else if (screenWidth < mediumBreakpoint) {
      return medium ?? small;
    } else {
      return large;
    }
  }

  /// Adapt card width: on wide screens, prevent cards from stretching excessively.
  static double maxCardWidth(BuildContext context, {double defaultMax = 680.0}) {
    final screenWidth = width(context);
    return math.min(screenWidth, defaultMax);
  }

  /// Adapt dialog width:
  /// Clamped between 280dp and 460dp.
  static double dialogWidth(BuildContext context) {
    final screenWidth = width(context);
    return math.min(screenWidth * 0.90, 460.0);
  }

  /// Responsive icon/image dimension.
  static double iconSize(
    BuildContext context, {
    double small = 20.0,
    double medium = 24.0,
    double large = 28.0,
  }) {
    return value<double>(
      context,
      small: small,
      medium: medium,
      large: large,
    );
  }

  /// Adapt card corner radius.
  static double cardRadius(BuildContext context) {
    return isSmall(context) ? 10.0 : 14.0;
  }
}

/// Responsive widget builder that adapts to BoxConstraints or screen size.
class ResponsiveBuilder extends StatelessWidget {
  final Widget Function(
    BuildContext context,
    BoxConstraints constraints,
    DeviceScreenType screenType,
  ) builder;

  const ResponsiveBuilder({
    super.key,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = MediaQuery.sizeOf(context).width;
        final screenType = screenWidth < ResponsiveHelper.smallBreakpoint
            ? DeviceScreenType.small
            : screenWidth < ResponsiveHelper.mediumBreakpoint
                ? DeviceScreenType.medium
                : DeviceScreenType.large;

        return builder(context, constraints, screenType);
      },
    );
  }
}

/// Responsive layout switcher widget.
class ResponsiveLayout extends StatelessWidget {
  final Widget mobile;
  final Widget? smallMobile;
  final Widget? tablet;

  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.smallMobile,
    this.tablet,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;

    if (screenWidth < ResponsiveHelper.smallBreakpoint && smallMobile != null) {
      return smallMobile!;
    }

    if (screenWidth >= ResponsiveHelper.mediumBreakpoint && tablet != null) {
      return tablet!;
    }

    return mobile;
  }
}
