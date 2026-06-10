import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/validators.dart';
import '../../models/service_category_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/service_request_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/brand_widgets.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/responsive_layout.dart';

class CreateRequestScreen extends StatefulWidget {
  const CreateRequestScreen({super.key, required this.category});

  final ServiceCategoryModel? category;

  @override
  State<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends State<CreateRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthProvider>().userId;
      final userProvider = context.read<UserProvider>();
      if (userId != null && userProvider.user == null) {
        userProvider.loadUser(userId);
      }
    });
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || widget.category == null) return;
    final user = context.read<UserProvider>().user;
    if (user == null) {
      _showMessage('Profile is still loading. Please try again.');
      return;
    }

    final requestProvider = context.read<ServiceRequestProvider>();
    final success = await requestProvider.createRequest(
      user: user,
      category: widget.category!,
      description: _descriptionController.text,
      addressOverride: _addressController.text,
    );
    if (!mounted) return;
    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Service request created.')));
    } else {
      _showMessage(requestProvider.error ?? 'Could not create request.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final requestProvider = context.watch<ServiceRequestProvider>();
    final category = widget.category;
    final accent = category == null
        ? Theme.of(context).colorScheme.primary
        : BrandColors.forKey(category.id);

    return BrandedScaffold(
      appBar: AppBar(title: const BrandMark(showName: false)),
      body: category == null
          ? const EmptyStateWidget(
              icon: Icons.error_outline_rounded,
              title: 'Category missing',
              message: 'Please go back and select a service category.',
            )
          : ResponsivePage(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    BrandHeader(
                      eyebrow: 'New service request',
                      title: category.name,
                      subtitle:
                          'Describe the job clearly so nearby providers can understand the work before accepting it.',
                      icon: AppConstants.iconForName(category.iconName),
                      gradientColors: [
                        accent,
                        BrandColors.teal,
                        BrandColors.sky,
                      ],
                      pills: const [
                        BrandHeaderPill(
                          icon: Icons.description_rounded,
                          text: 'Job details',
                        ),
                        BrandHeaderPill(
                          icon: Icons.place_rounded,
                          text: 'Service location',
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
                              controller: _descriptionController,
                              label: 'Describe the service needed',
                              maxLines: 5,
                              validator: (value) => Validators.minLength(
                                value,
                                10,
                                'Description',
                              ),
                              prefixIcon: Icons.description_rounded,
                            ),
                            const SizedBox(height: 14),
                            CustomTextField(
                              controller: _addressController,
                              label: 'Address override',
                              hint: 'Leave blank to use your saved address',
                              maxLines: 3,
                              prefixIcon: Icons.place_rounded,
                            ),
                            const SizedBox(height: 22),
                            CustomButton(
                              label: 'Create Request',
                              icon: Icons.send_rounded,
                              isLoading: requestProvider.isSubmitting,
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
