import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/brand_widgets.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/responsive_layout.dart';

class UserRegisterScreen extends StatefulWidget {
  const UserRegisterScreen({super.key});

  @override
  State<UserRegisterScreen> createState() => _UserRegisterScreenState();
}

class _UserRegisterScreenState extends State<UserRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _addressController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final success = await auth.registerUser(
      fullName: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      password: _passwordController.text,
      address: _addressController.text,
    );
    if (!mounted) return;
    if (success) {
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(auth.destinationRoute, (_) => false);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error ?? 'Registration failed')),
      );
    }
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
                eyebrow: 'Customer account',
                title: 'Request trusted services faster',
                subtitle:
                    'Save your contact details once, then create home-service requests with less typing next time.',
                icon: Icons.person_add_alt_1_rounded,
                gradientColors: BrandColors.userGradient,
                pills: [
                  BrandHeaderPill(
                    icon: Icons.place_rounded,
                    text: 'Saved location',
                  ),
                  BrandHeaderPill(
                    icon: Icons.assignment_rounded,
                    text: 'Request history',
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
                        controller: _nameController,
                        label: 'Full name',
                        validator: (value) =>
                            Validators.required(value, fieldName: 'Full name'),
                        prefixIcon: Icons.person_rounded,
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        controller: _emailController,
                        label: 'Email',
                        keyboardType: TextInputType.emailAddress,
                        validator: Validators.email,
                        prefixIcon: Icons.email_rounded,
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        controller: _phoneController,
                        label: 'Phone number',
                        keyboardType: TextInputType.phone,
                        validator: Validators.phone,
                        prefixIcon: Icons.phone_rounded,
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        controller: _passwordController,
                        label: 'Password',
                        obscureText: true,
                        validator: Validators.password,
                        prefixIcon: Icons.lock_rounded,
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        controller: _addressController,
                        label: 'Address/location',
                        maxLines: 3,
                        validator: (value) => Validators.required(
                          value,
                          fieldName: 'Address/location',
                        ),
                        prefixIcon: Icons.place_rounded,
                      ),
                      const SizedBox(height: 22),
                      CustomButton(
                        label: 'Create User Account',
                        icon: Icons.person_add_alt_1_rounded,
                        isLoading: auth.isLoading,
                        onPressed: _submit,
                      ),
                    ],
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
