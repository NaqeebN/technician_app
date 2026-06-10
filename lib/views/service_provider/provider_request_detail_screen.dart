import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../models/service_request_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/service_request_provider.dart';
import '../../widgets/brand_widgets.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/responsive_layout.dart';

class ProviderRequestDetailScreen extends StatelessWidget {
  const ProviderRequestDetailScreen({super.key, required this.request});

  final ServiceRequestModel? request;

  @override
  Widget build(BuildContext context) {
    final item = request;
    final requestProvider = context.watch<ServiceRequestProvider>();
    final providerId = context.watch<AuthProvider>().userId;
    final accent = item == null
        ? Theme.of(context).colorScheme.primary
        : BrandColors.forKey(item.categoryId);

    return BrandedScaffold(
      appBar: AppBar(title: const BrandMark(showName: false)),
      body: item == null
          ? const EmptyStateWidget(
              icon: Icons.error_outline_rounded,
              title: 'Request missing',
              message: 'Please return to your dashboard.',
            )
          : ResponsivePage(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    BrandHeader(
                      eyebrow: 'Job detail',
                      title: item.categoryName,
                      subtitle: item.description,
                      icon: _iconForRequest(item),
                      gradientColors: [
                        BrandColors.deepTeal,
                        accent,
                        BrandColors.orange,
                      ],
                      pills: [
                        BrandHeaderPill(
                          icon: Icons.flag_rounded,
                          text: AppConstants.readableStatus(item.status),
                        ),
                        BrandHeaderPill(
                          icon: Icons.person_rounded,
                          text: item.userName,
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
                      icon: Icons.person_rounded,
                      title: 'Customer',
                      value: item.userName,
                      color: BrandColors.blue,
                    ),
                    _DetailTile(
                      icon: Icons.phone_rounded,
                      title: 'Phone',
                      value: item.userPhone,
                      color: BrandColors.green,
                    ),
                    _DetailTile(
                      icon: Icons.place_rounded,
                      title: 'Address',
                      value: item.userAddress,
                      color: BrandColors.orange,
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
                      color: BrandColors.violet,
                    ),
                    _DetailTile(
                      icon: Icons.schedule_rounded,
                      title: 'Created',
                      value: DateFormat(
                        'MMM d, y h:mm a',
                      ).format(item.createdAt),
                      color: BrandColors.sky,
                    ),
                    const SizedBox(height: 18),
                    ..._actions(
                      context,
                      item,
                      providerId,
                      requestProvider.isSubmitting,
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  List<Widget> _actions(
    BuildContext context,
    ServiceRequestModel item,
    String? providerId,
    bool isSubmitting,
  ) {
    if (providerId == null) return const [];

    if (item.status == AppConstants.requestPending) {
      return [
        CustomButton(
          label: 'Accept Request',
          icon: Icons.check_circle_rounded,
          isLoading: isSubmitting,
          onPressed: () async {
            final success = await context
                .read<ServiceRequestProvider>()
                .acceptRequest(requestId: item.id, providerId: providerId);
            if (context.mounted && success) Navigator.pop(context);
          },
        ),
      ];
    }

    if (item.assignedProviderId != providerId) {
      return const [];
    }

    if (item.status == AppConstants.requestAccepted) {
      return [
        CustomButton(
          label: 'Mark In Progress',
          icon: Icons.play_circle_rounded,
          isLoading: isSubmitting,
          onPressed: () async {
            final success = await context
                .read<ServiceRequestProvider>()
                .startRequest(item.id);
            if (context.mounted && success) Navigator.pop(context);
          },
        ),
      ];
    }

    if (item.status == AppConstants.requestInProgress) {
      return [
        CustomButton(
          label: 'Mark Completed',
          icon: Icons.done_all_rounded,
          isLoading: isSubmitting,
          onPressed: () async {
            final success = await context
                .read<ServiceRequestProvider>()
                .completeRequest(item.id);
            if (context.mounted && success) Navigator.pop(context);
          },
        ),
      ];
    }

    return const [];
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
