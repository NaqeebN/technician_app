import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/service_provider_provider.dart';
import '../../providers/service_request_provider.dart';
import '../../providers/user_provider.dart';
import '../../routes/app_routes.dart';
import '../../widgets/brand_widgets.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/responsive_layout.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final userProvider = context.read<UserProvider>();
    final serviceProvider = context.read<ServiceProviderProvider>();
    final requestProvider = context.read<ServiceRequestProvider>();

    await auth.logout();
    userProvider.clear();
    serviceProvider.clear();
    requestProvider.clear();
    if (!context.mounted) return;
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.roleSelection, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return ResponsivePage(
      child: ListView(
        children: [
          BrandHeader(
            eyebrow: 'Preferences',
            title: 'Settings',
            subtitle: 'Manage your session and app preferences.',
            icon: Icons.settings_rounded,
            gradientColors: const [
              BrandColors.deepTeal,
              BrandColors.teal,
              BrandColors.blue,
            ],
            pills: [
              BrandHeaderPill(
                icon: Icons.account_circle_rounded,
                text: auth.role ?? 'Signed in',
              ),
              const BrandHeaderPill(
                icon: Icons.security_rounded,
                text: 'Secure session',
              ),
            ],
          ),
          const SizedBox(height: 18),
          BrandPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const BrandSectionHeader(
                  title: 'Account',
                  subtitle: 'Sign out and clear the local workspace state.',
                ),
                const SizedBox(height: 14),
                CustomButton(
                  label: 'Logout',
                  icon: Icons.logout_rounded,
                  isLoading: auth.isLoading,
                  variant: CustomButtonVariant.outlined,
                  onPressed: () => _logout(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
