import 'package:flutter/material.dart';

import '../core/utils/responsive_helper.dart';

class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    super.key,
    required this.phone,
    required this.tablet,
  });

  final Widget phone;
  final Widget tablet;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > ResponsiveHelper.phoneMax) {
          return tablet;
        }
        return phone;
      },
    );
  }
}

class ResponsivePage extends StatelessWidget {
  const ResponsivePage({
    super.key,
    required this.child,
    this.padding,
  });

  final Widget child;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: ResponsiveHelper.contentMaxWidth(context)),
          child: Padding(
            padding: padding ?? ResponsiveHelper.pagePadding(context),
            child: child,
          ),
        ),
      ),
    );
  }
}
