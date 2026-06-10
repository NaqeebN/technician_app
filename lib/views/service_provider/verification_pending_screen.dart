import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../routes/app_routes.dart';
import '../../widgets/brand_widgets.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/responsive_layout.dart';

class VerificationPendingScreen extends StatelessWidget {
  const VerificationPendingScreen({super.key});

  Future<void> _refresh(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    await auth.initialize();
    if (!context.mounted) return;
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(auth.destinationRoute, (_) => false);
  }

  Future<void> _logout(BuildContext context) async {
    await context.read<AuthProvider>().logout();
    if (!context.mounted) return;
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.roleSelection, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return BrandedScaffold(
      body: ResponsivePage(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const BrandHeader(
                eyebrow: 'Provider verification',
                title: 'Verification pending',
                subtitle:
                    'Your service provider account is under review. Refresh anytime to check whether your workspace is ready.',
                icon: Icons.pending_actions_rounded,
                gradientColors: BrandColors.providerGradient,
                pills: [
                  BrandHeaderPill(
                    icon: Icons.fact_check_rounded,
                    text: 'Document review',
                  ),
                  BrandHeaderPill(
                    icon: Icons.workspace_premium_rounded,
                    text: 'Provider access',
                  ),
                ],
              ),
              const SizedBox(height: 18),
              BrandPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const BrandSectionHeader(
                      title: 'Account status',
                      subtitle:
                          'We will route you to the right workspace once your account status changes.',
                    ),
                    const SizedBox(height: 16),
                    CustomButton(
                      label: 'Refresh Status',
                      icon: Icons.refresh_rounded,
                      isLoading: auth.isLoading || auth.isInitializing,
                      onPressed: () => _refresh(context),
                    ),
                    const SizedBox(height: 10),
                    CustomButton(
                      label: 'Logout',
                      icon: Icons.logout_rounded,
                      variant: CustomButtonVariant.outlined,
                      onPressed: () => _logout(context),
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
