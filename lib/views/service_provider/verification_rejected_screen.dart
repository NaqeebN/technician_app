import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../routes/app_routes.dart';
import '../../widgets/brand_widgets.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/responsive_layout.dart';

class VerificationRejectedScreen extends StatelessWidget {
  const VerificationRejectedScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    await context.read<AuthProvider>().logout();
    if (!context.mounted) return;
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.roleSelection, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return BrandedScaffold(
      body: ResponsivePage(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const BrandHeader(
                eyebrow: 'Provider verification',
                title: 'Verification rejected',
                subtitle:
                    'Your account could not be approved. Contact support with updated documents before trying again.',
                icon: Icons.block_rounded,
                gradientColors: BrandColors.alertGradient,
                pills: [
                  BrandHeaderPill(
                    icon: Icons.report_problem_rounded,
                    text: 'Action required',
                  ),
                  BrandHeaderPill(
                    icon: Icons.description_rounded,
                    text: 'Update documents',
                  ),
                ],
              ),
              const SizedBox(height: 18),
              BrandPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const BrandSectionHeader(
                      title: 'Next step',
                      subtitle:
                          'Sign out for now and coordinate the document update with support.',
                    ),
                    const SizedBox(height: 16),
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
