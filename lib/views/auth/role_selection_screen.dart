import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../routes/app_routes.dart';
import '../../widgets/brand_widgets.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/responsive_layout.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BrandedScaffold(
      body: ResponsivePage(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const BrandMark(),
              const SizedBox(height: 20),
              const BrandHeader(
                eyebrow: 'Service marketplace',
                title: AppConstants.appName,
                subtitle:
                    'Book trusted help for repairs, cleaning, maintenance, and urgent home jobs from one focused workspace.',
                icon: Icons.handyman_rounded,
                gradientColors: BrandColors.authGradient,
                pills: [
                  BrandHeaderPill(
                    icon: Icons.verified_user_rounded,
                    text: 'Verified providers',
                  ),
                  BrandHeaderPill(
                    icon: Icons.assignment_turned_in_rounded,
                    text: 'Live request tracking',
                  ),
                  BrandHeaderPill(
                    icon: Icons.home_repair_service_rounded,
                    text: 'Home and field services',
                  ),
                ],
              ),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 640;
                  final highlights = [
                    const _RoleHighlight(
                      icon: Icons.person_search_rounded,
                      title: 'For customers',
                      message:
                          'Choose a service and keep every request visible.',
                      color: BrandColors.blue,
                    ),
                    const _RoleHighlight(
                      icon: Icons.engineering_rounded,
                      title: 'For providers',
                      message:
                          'See matching jobs and move work through stages.',
                      color: BrandColors.orange,
                    ),
                  ];

                  if (!isWide) {
                    return Column(
                      children: [
                        highlights[0],
                        const SizedBox(height: 12),
                        highlights[1],
                      ],
                    );
                  }

                  return Row(
                    children: [
                      Expanded(child: highlights[0]),
                      const SizedBox(width: 12),
                      Expanded(child: highlights[1]),
                    ],
                  );
                },
              ),
              const SizedBox(height: 18),
              BrandPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CustomButton(
                      label: 'Login',
                      icon: Icons.login_rounded,
                      onPressed: () =>
                          Navigator.pushNamed(context, AppRoutes.login),
                    ),
                    const SizedBox(height: 12),
                    CustomButton(
                      label: 'Register as User',
                      icon: Icons.person_add_alt_1_rounded,
                      variant: CustomButtonVariant.outlined,
                      onPressed: () =>
                          Navigator.pushNamed(context, AppRoutes.userRegister),
                    ),
                    const SizedBox(height: 12),
                    CustomButton(
                      label: 'Join as Service Provider',
                      icon: Icons.engineering_rounded,
                      variant: CustomButtonVariant.outlined,
                      onPressed: () => Navigator.pushNamed(
                        context,
                        AppRoutes.providerRegister,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleHighlight extends StatelessWidget {
  const _RoleHighlight({
    required this.icon,
    required this.title,
    required this.message,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String message;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BrandPanel(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          BrandIconTile(icon: icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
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
