import 'package:flutter/material.dart';

class ResponsiveHelper {
  const ResponsiveHelper._();

  static const smallPhoneMax = 360.0;
  static const phoneMax = 599.0;
  static const largePhoneMax = 839.0;
  static const tabletMax = 1199.0;
  static const largeTabletMax = 1439.0;

  static double width(BuildContext context) => MediaQuery.sizeOf(context).width;

  static bool isSmallPhone(BuildContext context) => width(context) < smallPhoneMax;

  static bool isPhone(BuildContext context) => width(context) <= phoneMax;

  static bool isTablet(BuildContext context) => width(context) > phoneMax;

  static bool isLargeTablet(BuildContext context) => width(context) > tabletMax;

  static int categoryColumnCount(BuildContext context) {
    final value = width(context);
    if (value <= phoneMax) return 2;
    if (value <= largePhoneMax) return 3;
    if (value <= tabletMax) return 4;
    if (value <= largeTabletMax) return 5;
    return 6;
  }

  static double contentMaxWidth(BuildContext context) {
    final value = width(context);
    if (value <= phoneMax) return double.infinity;
    if (value <= tabletMax) return 860;
    return 1120;
  }

  static EdgeInsets pagePadding(BuildContext context) {
    final value = width(context);
    if (value < 380) return const EdgeInsets.all(16);
    if (value <= phoneMax) return const EdgeInsets.all(20);
    if (value <= tabletMax) return const EdgeInsets.all(28);
    return const EdgeInsets.symmetric(horizontal: 40, vertical: 32);
  }
}
