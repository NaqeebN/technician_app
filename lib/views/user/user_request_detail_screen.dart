import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../models/service_request_model.dart';
import '../../providers/service_request_provider.dart';
import '../../widgets/brand_widgets.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/responsive_layout.dart';

class UserRequestDetailScreen extends StatelessWidget {
  const UserRequestDetailScreen({super.key, required this.request});

  final ServiceRequestModel? request;

  @override
  Widget build(BuildContext context) {
    final item = request;
    final requestProvider = context.watch<ServiceRequestProvider>();
    final accent = item == null
        ? Theme.of(context).colorScheme.primary
        : BrandColors.forKey(item.categoryId);

    return BrandedScaffold(
      appBar: AppBar(title: const BrandMark(showName: false)),
      body: item == null
          ? const EmptyStateWidget(
              icon: Icons.error_outline_rounded,
              title: 'Request missing',
              message: 'Please return to your request list.',
            )
          : ResponsivePage(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    BrandHeader(
                      eyebrow: 'Request details',
                      title: item.categoryName,
                      subtitle: item.description,
                      icon: _iconForRequest(item),
                      gradientColors: [
                        accent,
                        BrandColors.teal,
                        BrandColors.sky,
                      ],
                      pills: [
                        BrandHeaderPill(
                          icon: Icons.flag_rounded,
                          text: AppConstants.readableStatus(item.status),
                        ),
                        BrandHeaderPill(
                          icon: Icons.schedule_rounded,
                          text: DateFormat(
                            'MMM d, h:mm a',
                          ).format(item.createdAt),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _DetailTile(
                      icon: Icons.home_repair_service_rounded,
                      title: 'Service',
                      value: item.categoryName,
                      color: accent,
                    ),
                    _DetailTile(
                      icon: Icons.flag_rounded,
                      title: 'Status',
                      value: AppConstants.readableStatus(item.status),
                      color: _statusColor(item.status),
                    ),
                    _DetailTile(
                      icon: Icons.description_rounded,
                      title: 'Description',
                      value: item.description,
                      color: BrandColors.blue,
                    ),
                    _DetailTile(
                      icon: Icons.place_rounded,
                      title: 'Address',
                      value: item.userAddress,
                      color: BrandColors.orange,
                    ),
                    _DetailTile(
                      icon: Icons.schedule_rounded,
                      title: 'Created',
                      value: DateFormat(
                        'MMM d, y h:mm a',
                      ).format(item.createdAt),
                      color: BrandColors.sky,
                    ),
                    if (item.assignedProviderId != null)
                      _DetailTile(
                        icon: Icons.engineering_rounded,
                        title: 'Assigned provider',
                        value: item.assignedProviderId!,
                        color: BrandColors.violet,
                      ),
                    if (item.isActive) ...[
                      const SizedBox(height: 18),
                      CustomButton(
                        label: 'Cancel Request',
                        icon: Icons.cancel_rounded,
                        variant: CustomButtonVariant.outlined,
                        isLoading: requestProvider.isSubmitting,
                        onPressed: () async {
                          final success = await context
                              .read<ServiceRequestProvider>()
                              .cancelRequest(item.id);
                          if (context.mounted && success) {
                            Navigator.pop(context);
                          }
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: BrandInfoTile(
        icon: icon,
        label: title,
        value: value,
        color: color,
      ),
    );
  }
}

IconData _iconForRequest(ServiceRequestModel request) {
  switch (request.categoryId) {
    case 'maid':
    case 'cleaner':
      return Icons.cleaning_services_rounded;
    case 'mechanic':
      return Icons.build_rounded;
    case 'electrician':
      return Icons.bolt_rounded;
    case 'plumber':
      return Icons.plumbing_rounded;
    case 'ac_technician':
      return Icons.ac_unit_rounded;
    case 'carpenter':
      return Icons.carpenter_rounded;
    case 'painter':
      return Icons.format_paint_rounded;
    default:
      return Icons.handyman_rounded;
  }
}

Color _statusColor(String status) {
  switch (status) {
    case AppConstants.requestAccepted:
      return BrandColors.violet;
    case AppConstants.requestInProgress:
      return BrandColors.blue;
    case AppConstants.requestCompleted:
      return BrandColors.green;
    case AppConstants.requestCancelled:
      return BrandColors.rose;
    default:
      return BrandColors.orange;
  }
}
