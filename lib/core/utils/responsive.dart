import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

enum ScreenSize { mobile, tablet, desktop }

class Responsive {
  Responsive._();

  static ScreenSize screenSizeOf(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= AppConstants.desktopBreakpoint) {
      return ScreenSize.desktop;
    }
    if (width >= AppConstants.tabletBreakpoint) {
      return ScreenSize.tablet;
    }
    return ScreenSize.mobile;
  }

  static bool isDesktop(BuildContext context) =>
      screenSizeOf(context) == ScreenSize.desktop;

  static bool isTablet(BuildContext context) =>
      screenSizeOf(context) == ScreenSize.tablet;

  static bool isMobile(BuildContext context) =>
      screenSizeOf(context) == ScreenSize.mobile;

  static bool isTabletOrAbove(BuildContext context) =>
      !isMobile(context);

  static T value<T>({
    required BuildContext context,
    required T mobile,
    T? tablet,
    required T desktop,
  }) {
    final size = screenSizeOf(context);
    switch (size) {
      case ScreenSize.desktop:
        return desktop;
      case ScreenSize.tablet:
        return tablet ?? desktop;
      case ScreenSize.mobile:
        return mobile;
    }
  }

  static double contentMaxWidth(BuildContext context) {
    return value(
      context: context,
      mobile: double.infinity,
      tablet: 900,
      desktop: 1400,
    );
  }

  static EdgeInsets pagePadding(BuildContext context) {
    return EdgeInsets.all(
      value(
        context: context,
        mobile: 16,
        tablet: 24,
        desktop: 32,
      ),
    );
  }
}
