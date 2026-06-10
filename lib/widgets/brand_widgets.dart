import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';

class BrandColors {
  const BrandColors._();

  static const ink = Color(0xFF10201F);
  static const teal = Color(0xFF0B7A75);
  static const deepTeal = Color(0xFF134E4A);
  static const sky = Color(0xFF0891B2);
  static const blue = Color(0xFF2563EB);
  static const orange = Color(0xFFFF8A3D);
  static const amber = Color(0xFFCA8A04);
  static const green = Color(0xFF16A34A);
  static const rose = Color(0xFFE11D48);
  static const violet = Color(0xFF7C3AED);
  static const border = Color(0xFFDDE9E5);
  static const softSurface = Color(0xFFF3F7F6);

  static const userGradient = [teal, sky, blue];
  static const providerGradient = [deepTeal, teal, orange];
  static const authGradient = [deepTeal, teal, sky];
  static const alertGradient = [orange, amber, rose];

  static Color forKey(String value) {
    const colors = [teal, blue, rose, orange, green, violet, sky, amber];
    final index = value.hashCode.abs() % colors.length;
    return colors[index];
  }
}

class BrandedScaffold extends StatelessWidget {
  const BrandedScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.backgroundColor,
    this.showPattern = true,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final Color? backgroundColor;
  final bool showPattern;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar,
      backgroundColor:
          backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
      body: BrandedBackground(
        showPattern: showPattern,
        backgroundColor: backgroundColor,
        child: body,
      ),
    );
  }
}

class BrandedBackground extends StatelessWidget {
  const BrandedBackground({
    super.key,
    required this.child,
    this.backgroundColor,
    this.showPattern = true,
  });

  final Widget child;
  final Color? backgroundColor;
  final bool showPattern;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
      child: Stack(
        children: [
          if (showPattern)
            Positioned.fill(
              child: CustomPaint(
                painter: _BrandBackgroundPainter(
                  primary: Theme.of(context).colorScheme.primary,
                  accent: Theme.of(context).colorScheme.secondary,
                ),
              ),
            ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.showName = true,
    this.light = false,
    this.iconSize = 24,
  });

  final bool showName;
  final bool light;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final textColor = light ? Colors.white : BrandColors.ink;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [BrandColors.orange, BrandColors.teal],
            ),
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: BrandColors.teal.withValues(alpha: 0.18),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(9),
            child: Icon(
              Icons.home_repair_service_rounded,
              color: Colors.white,
              size: iconSize,
            ),
          ),
        ),
        if (showName) ...[
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              AppConstants.appName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: textColor,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class BrandIconTile extends StatelessWidget {
  const BrandIconTile({
    super.key,
    required this.icon,
    this.color,
    this.size = 24,
    this.padding = 12,
    this.light = false,
  });

  final IconData icon;
  final Color? color;
  final double size;
  final double padding;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? Theme.of(context).colorScheme.primary;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: light
            ? Colors.white.withValues(alpha: 0.16)
            : effectiveColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: light
              ? Colors.white.withValues(alpha: 0.18)
              : effectiveColor.withValues(alpha: 0.14),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Icon(
          icon,
          color: light ? Colors.white : effectiveColor,
          size: size,
        ),
      ),
    );
  }
}

class BrandPanel extends StatelessWidget {
  const BrandPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor ?? BrandColors.border),
        boxShadow: [
          BoxShadow(
            color: BrandColors.ink.withValues(alpha: 0.05),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

class BrandHeader extends StatelessWidget {
  const BrandHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.eyebrow,
    this.gradientColors = BrandColors.userGradient,
    this.actions = const [],
    this.pills = const [],
    this.trailing,
  });

  final String? eyebrow;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradientColors;
  final List<Widget> actions;
  final List<Widget> pills;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final isNarrow = MediaQuery.sizeOf(context).width < 420;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final narrowTextWidth = screenWidth > 96 ? screenWidth - 96 : 240.0;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: gradientColors.first.withValues(alpha: 0.18),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _HeaderPatternPainter(
                  color: Colors.white.withValues(alpha: 0.12),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(isNarrow ? 18 : 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.start,
                    runSpacing: 16,
                    children: [
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: isNarrow ? narrowTextWidth : 620,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (eyebrow != null && eyebrow!.isNotEmpty) ...[
                              BrandLabel(
                                text: eyebrow!,
                                color: Colors.white,
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.14,
                                ),
                                icon: Icons.auto_awesome_rounded,
                                light: true,
                              ),
                              const SizedBox(height: 12),
                            ],
                            Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              subtitle,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.86),
                                    height: 1.35,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (actions.isNotEmpty) ...actions,
                          trailing ?? BrandIconTile(icon: icon, light: true),
                        ],
                      ),
                    ],
                  ),
                  if (pills.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Wrap(spacing: 10, runSpacing: 10, children: pills),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BrandHeaderPill extends StatelessWidget {
  const BrandHeaderPill({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final maxPillWidth = width < 420 ? width - 64 : 360.0;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: maxPillWidth < 180 ? 180 : maxPillWidth,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BrandLabel extends StatelessWidget {
  const BrandLabel({
    super.key,
    required this.text,
    this.icon,
    this.color,
    this.backgroundColor,
    this.light = false,
  });

  final String text;
  final IconData? icon;
  final Color? color;
  final Color? backgroundColor;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final effectiveColor = color ?? scheme.primary;
    final maxLabelWidth = MediaQuery.sizeOf(context).width > 120
        ? MediaQuery.sizeOf(context).width - 48
        : 120.0;

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxLabelWidth),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: backgroundColor ?? effectiveColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: light
                ? Colors.white.withValues(alpha: 0.18)
                : effectiveColor.withValues(alpha: 0.14),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14, color: effectiveColor),
                const SizedBox(width: 5),
              ],
              Flexible(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: effectiveColor,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BrandStatTile extends StatelessWidget {
  const BrandStatTile({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BrandPanel(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          BrandIconTile(icon: icon, color: color, size: 21, padding: 9),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BrandInfoTile extends StatelessWidget {
  const BrandInfoTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveColor = color ?? theme.colorScheme.primary;

    return BrandPanel(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BrandIconTile(
            icon: icon,
            color: effectiveColor,
            size: 20,
            padding: 9,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: effectiveColor,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value.isEmpty ? 'Not available' : value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: BrandColors.ink.withValues(alpha: 0.82),
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BrandSectionHeader extends StatelessWidget {
  const BrandSectionHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: 10,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class BrandDivider extends StatelessWidget {
  const BrandDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.28),
            Theme.of(context).colorScheme.secondary.withValues(alpha: 0.22),
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}

class _BrandBackgroundPainter extends CustomPainter {
  const _BrandBackgroundPainter({required this.primary, required this.accent});

  final Color primary;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final topPaint = Paint()..color = primary.withValues(alpha: 0.07);
    final topPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.13)
      ..lineTo(0, size.height * 0.27)
      ..close();
    canvas.drawPath(topPath, topPaint);

    final bottomPaint = Paint()..color = accent.withValues(alpha: 0.055);
    final bottomPath = Path()
      ..moveTo(0, size.height * 0.82)
      ..lineTo(size.width, size.height * 0.68)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(bottomPath, bottomPaint);

    final stripePaint = Paint()
      ..color = primary.withValues(alpha: 0.035)
      ..strokeWidth = 1;
    for (double x = -size.height; x < size.width; x += 46) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        stripePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BrandBackgroundPainter oldDelegate) {
    return primary != oldDelegate.primary || accent != oldDelegate.accent;
  }
}

class _HeaderPatternPainter extends CustomPainter {
  const _HeaderPatternPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.3;

    for (double x = -size.height; x < size.width; x += 38) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }

    final blockPaint = Paint()..color = Colors.white.withValues(alpha: 0.08);
    final block = Path()
      ..moveTo(size.width * 0.66, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(size.width * 0.82, size.height)
      ..close();
    canvas.drawPath(block, blockPaint);
  }

  @override
  bool shouldRepaint(covariant _HeaderPatternPainter oldDelegate) {
    return color != oldDelegate.color;
  }
}
