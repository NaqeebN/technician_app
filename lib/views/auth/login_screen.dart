import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';

import '../../core/constants/demo_accounts.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/brand_widgets.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/responsive_layout.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final success = await auth.login(
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;
    if (success) {
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(auth.destinationRoute, (_) => false);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(auth.error ?? 'Login failed')));
    }
  }

  Future<void> _loginWithDemoAccount(String email) async {
    _emailController.text = email;
    _passwordController.text = DemoAccounts.password;
    await _submit();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return BrandedScaffold(
      appBar: AppBar(title: const BrandMark(showName: false)),
      body: ResponsivePage(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const BrandHeader(
                eyebrow: 'Secure sign in',
                title: 'Welcome back',
                subtitle:
                    'Pick up your requests, provider queue, and account details in one branded workspace.',
                icon: Icons.login_rounded,
                gradientColors: BrandColors.authGradient,
                pills: [
                  BrandHeaderPill(
                    icon: Icons.verified_user_rounded,
                    text: 'Verified access',
                  ),
                  BrandHeaderPill(
                    icon: Icons.notifications_active_rounded,
                    text: 'Request updates',
                  ),
                ],
              ),
              const SizedBox(height: 18),
              BrandPanel(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CustomTextField(
                        controller: _emailController,
                        label: 'Email',
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: Validators.email,
                        prefixIcon: Icons.email_rounded,
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        controller: _passwordController,
                        label: 'Password',
                        obscureText: true,
                        validator: Validators.password,
                        prefixIcon: Icons.lock_rounded,
                      ),
                      const SizedBox(height: 22),
                      CustomButton(
                        label: 'Login',
                        icon: Icons.login_rounded,
                        isLoading: auth.isLoading,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ),
              if (kDebugMode) ...[
                const SizedBox(height: 14),
                BrandPanel(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BrandSectionHeader(
                        title: 'Demo access',
                        subtitle: 'Jump into either role with seeded accounts.',
                        trailing: BrandLabel(
                          text: 'Debug',
                          icon: Icons.code_rounded,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      CustomButton(
                        label: 'Demo User',
                        icon: Icons.person_rounded,
                        isLoading: auth.isLoading,
                        variant: CustomButtonVariant.outlined,
                        onPressed: () =>
                            _loginWithDemoAccount(DemoAccounts.userEmail),
                      ),
                      const SizedBox(height: 12),
                      CustomButton(
                        label: 'Demo Provider',
                        icon: Icons.engineering_rounded,
                        isLoading: auth.isLoading,
                        variant: CustomButtonVariant.outlined,
                        onPressed: () =>
                            _loginWithDemoAccount(DemoAccounts.providerEmail),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
