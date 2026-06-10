import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/utils/validators.dart';
import '../../models/service_category_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/category_provider.dart';
import '../../widgets/brand_widgets.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/document_upload_box.dart';
import '../../widgets/profile_avatar_picker.dart';
import '../../widgets/responsive_layout.dart';

class ProviderRegisterScreen extends StatefulWidget {
  const ProviderRegisterScreen({super.key});

  @override
  State<ProviderRegisterScreen> createState() => _ProviderRegisterScreenState();
}

class _ProviderRegisterScreenState extends State<ProviderRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _addressController = TextEditingController();
  final _experienceController = TextEditingController();
  final _cnicController = TextEditingController();

  ServiceCategoryModel? _selectedCategory;
  XFile? _profilePhoto;
  PlatformFile? _verificationDocument;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryProvider>().loadCategories();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _addressController.dispose();
    _experienceController.dispose();
    _cnicController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      _showMessage('Please select a service category.');
      return;
    }
    if (_profilePhoto == null) {
      _showMessage('Please upload a profile photo.');
      return;
    }
    if (_verificationDocument == null) {
      _showMessage('Please upload a verification document.');
      return;
    }

    final auth = context.read<AuthProvider>();
    final success = await auth.registerServiceProvider(
      fullName: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      password: _passwordController.text,
      address: _addressController.text,
      serviceCategoryId: _selectedCategory!.id,
      serviceCategoryName: _selectedCategory!.name,
      experience: _experienceController.text,
      cnic: _cnicController.text,
      profilePhoto: _profilePhoto!,
      verificationDocument: _verificationDocument!,
    );
    if (!mounted) return;
    if (success) {
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(auth.destinationRoute, (_) => false);
    } else {
      _showMessage(auth.error ?? 'Registration failed');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final categories = context.watch<CategoryProvider>().categories;

    return BrandedScaffold(
      appBar: AppBar(title: const BrandMark(showName: false)),
      body: ResponsivePage(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const BrandHeader(
                eyebrow: 'Provider onboarding',
                title: 'Build your verified service profile',
                subtitle:
                    'Add your trade, experience, photo, and identity document so customers see a trustworthy professional.',
                icon: Icons.engineering_rounded,
                gradientColors: BrandColors.providerGradient,
                pills: [
                  BrandHeaderPill(
                    icon: Icons.verified_user_rounded,
                    text: 'Verification review',
                  ),
                  BrandHeaderPill(
                    icon: Icons.handyman_rounded,
                    text: 'Category matching',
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
                      const BrandSectionHeader(
                        title: 'Provider profile',
                        subtitle:
                            'Your customer-facing identity and service details.',
                      ),
                      const SizedBox(height: 18),
                      ProfileAvatarPicker(
                        selectedImage: _profilePhoto,
                        onSelected: (image) =>
                            setState(() => _profilePhoto = image),
                      ),
                      const SizedBox(height: 18),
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
                      const SizedBox(height: 16),
                      const BrandDivider(),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<ServiceCategoryModel>(
                        initialValue: _selectedCategory,
                        decoration: const InputDecoration(
                          labelText: 'Service category/type',
                          prefixIcon: Icon(Icons.category_rounded),
                        ),
                        items: categories
                            .map(
                              (category) => DropdownMenuItem(
                                value: category,
                                child: Text(category.name),
                              ),
                            )
                            .toList(),
                        validator: (value) => value == null
                            ? 'Service category is required'
                            : null,
                        onChanged: (value) =>
                            setState(() => _selectedCategory = value),
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        controller: _experienceController,
                        label: 'Experience',
                        hint: 'Example: 3 years',
                        validator: (value) =>
                            Validators.required(value, fieldName: 'Experience'),
                        prefixIcon: Icons.workspace_premium_rounded,
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        controller: _cnicController,
                        label: 'CNIC/ID number',
                        validator: (value) =>
                            Validators.minLength(value, 5, 'CNIC/ID number'),
                        prefixIcon: Icons.badge_rounded,
                      ),
                      const SizedBox(height: 14),
                      DocumentUploadBox(
                        selectedFile: _verificationDocument,
                        onSelected: (file) =>
                            setState(() => _verificationDocument = file),
                      ),
                      const SizedBox(height: 22),
                      CustomButton(
                        label: 'Submit for Verification',
                        icon: Icons.verified_user_rounded,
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
