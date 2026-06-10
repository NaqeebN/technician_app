import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/constants/app_constants.dart';
import '../models/service_request_model.dart';
import 'brand_widgets.dart';

class RequestCard extends StatelessWidget {
  const RequestCard({
    super.key,
    required this.request,
    required this.onTap,
    this.showCustomer = false,
  });

  final ServiceRequestModel request;
  final VoidCallback onTap;
  final bool showCustomer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final statusStyle = _statusStyle(request.status);
    final categoryAccent = BrandColors.forKey(request.categoryId);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: BrandColors.border),
            boxShadow: [
              BoxShadow(
                color: categoryAccent.withValues(alpha: 0.06),
                blurRadius: 22,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: Container(
                  width: 4,
                  decoration: BoxDecoration(
                    color: statusStyle.color,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(8),
                      bottomLeft: Radius.circular(8),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BrandIconTile(
                          icon: _iconForRequest(request),
                          color: categoryAccent,
                          size: 23,
                          padding: 10,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                request.categoryName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                DateFormat(
                                  'MMM d, h:mm a',
                                ).format(request.createdAt),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        _StatusChip(status: request.status),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      request.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurface.withValues(alpha: 0.78),
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _Meta(
                          icon: Icons.place_rounded,
                          text: request.userAddress,
                          color: categoryAccent,
                        ),
                        if (showCustomer)
                          _Meta(
                            icon: Icons.person_rounded,
                            text: request.userName,
                            color: statusStyle.color,
                          ),
                      ],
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

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final style = _statusStyle(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: style.tint,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: style.color.withValues(alpha: 0.18)),
      ),
      child: Text(
        AppConstants.readableStatus(status),
        style: TextStyle(
          color: style.color,
          fontSize: 12,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text, required this.color});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 280),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.1)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: color),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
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

_StatusStyle _statusStyle(String status) {
  switch (status) {
    case AppConstants.requestAccepted:
      return const _StatusStyle(Color(0xFF4F46E5), Color(0xFFEDE9FE));
    case AppConstants.requestInProgress:
      return const _StatusStyle(Color(0xFF2563EB), Color(0xFFDBEAFE));
    case AppConstants.requestCompleted:
      return const _StatusStyle(Color(0xFF16A34A), Color(0xFFDCFCE7));
    case AppConstants.requestCancelled:
      return const _StatusStyle(Color(0xFFDC2626), Color(0xFFFEE2E2));
    default:
      return const _StatusStyle(Color(0xFFEA580C), Color(0xFFFFEDD5));
  }
}

class _StatusStyle {
  const _StatusStyle(this.color, this.tint);

  final Color color;
  final Color tint;
}
