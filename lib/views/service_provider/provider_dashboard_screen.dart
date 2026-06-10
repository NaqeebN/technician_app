import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/responsive_helper.dart';
import '../../models/service_provider_model.dart';
import '../../models/service_request_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/service_provider_provider.dart';
import '../../providers/service_request_provider.dart';
import '../../routes/app_routes.dart';
import '../../widgets/brand_widgets.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/request_card.dart';

class ProviderDashboardScreen extends StatefulWidget {
  const ProviderDashboardScreen({super.key, this.onProfile, this.onSettings});

  final VoidCallback? onProfile;
  final VoidCallback? onSettings;

  @override
  State<ProviderDashboardScreen> createState() =>
      _ProviderDashboardScreenState();
}

class _ProviderDashboardScreenState extends State<ProviderDashboardScreen> {
  String? _watchedCategoryId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final providerId = context.read<AuthProvider>().userId;
      if (providerId != null) {
        context.read<ServiceProviderProvider>().watchProvider(providerId);
      }
    });
  }

  void _watchRequestsIfReady() {
    final auth = context.read<AuthProvider>();
    final provider = context.read<ServiceProviderProvider>().provider;
    if (provider == null || auth.userId == null) return;
    if (_watchedCategoryId == provider.serviceCategoryId) return;
    _watchedCategoryId = provider.serviceCategoryId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ServiceRequestProvider>().watchProviderRequests(
        categoryId: provider.serviceCategoryId,
        providerId: auth.userId!,
      );
    });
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
    final providerState = context.watch<ServiceProviderProvider>();
    final requestState = context.watch<ServiceRequestProvider>();
    final provider = providerState.provider;
    _watchRequestsIfReady();

    if (providerState.isLoading && provider == null) {
      return const BrandedScaffold(
        body: LoadingWidget(message: 'Loading dashboard'),
      );
    }

    if (provider != null &&
        provider.verificationStatus != AppConstants.verificationApproved) {
      final route =
          provider.verificationStatus == AppConstants.verificationRejected
          ? AppRoutes.verificationRejected
          : AppRoutes.verificationPending;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.of(context).pushNamedAndRemoveUntil(route, (_) => false);
        }
      });
    }

    final requests = requestState.providerRequests;
    final pendingCount = _statusCount(requests, AppConstants.requestPending);
    final acceptedCount = _statusCount(requests, AppConstants.requestAccepted);
    final inProgressCount = _statusCount(
      requests,
      AppConstants.requestInProgress,
    );
    final statColumns = ResponsiveHelper.isPhone(context) ? 2 : 4;

    return BrandedScaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: ResponsiveHelper.contentMaxWidth(context),
            ),
            child: Padding(
              padding: ResponsiveHelper.pagePadding(context),
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: _ProviderDashboardHero(
                      provider: provider,
                      requestCount: requests.length,
                      pendingCount: pendingCount,
                      onProfile:
                          widget.onProfile ??
                          () => Navigator.pushNamed(context, AppRoutes.profile),
                      onSettings:
                          widget.onSettings ??
                          () =>
                              Navigator.pushNamed(context, AppRoutes.settingss),
                      onLogout: () => _logout(context),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 18)),
                  SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: statColumns,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: ResponsiveHelper.isPhone(context)
                          ? 1.55
                          : 2.25,
                    ),
                    delegate: SliverChildListDelegate([
                      _StatTile(
                        icon: Icons.assignment_rounded,
                        value: requests.length.toString(),
                        label: 'Queue',
                        color: const Color(0xFF0F766E),
                      ),
                      _StatTile(
                        icon: Icons.pending_actions_rounded,
                        value: pendingCount.toString(),
                        label: 'Pending',
                        color: const Color(0xFFEA580C),
                      ),
                      _StatTile(
                        icon: Icons.handshake_rounded,
                        value: acceptedCount.toString(),
                        label: 'Accepted',
                        color: const Color(0xFF4F46E5),
                      ),
                      _StatTile(
                        icon: Icons.construction_rounded,
                        value: inProgressCount.toString(),
                        label: 'In progress',
                        color: const Color(0xFF2563EB),
                      ),
                    ]),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                  SliverToBoxAdapter(
                    child: _ProviderSectionHeader(
                      categoryName: provider?.serviceCategoryName,
                      requestCount: requests.length,
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 12)),
                  if (requestState.isLoading)
                    const SliverToBoxAdapter(
                      child: LoadingWidget(
                        message: 'Loading matching requests',
                      ),
                    )
                  else if (requests.isEmpty)
                    const SliverToBoxAdapter(
                      child: EmptyStateWidget(
                        icon: Icons.assignment_outlined,
                        title: 'No matching requests',
                        message:
                            'Requests in your selected category will appear here.',
                      ),
                    )
                  else
                    SliverList.separated(
                      itemBuilder: (context, index) {
                        final request = requests[index];
                        return RequestCard(
                          request: request,
                          showCustomer: true,
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.providerRequestDetail,
                            arguments: request,
                          ),
                        );
                      },
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemCount: requests.length,
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 12)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProviderDashboardHero extends StatelessWidget {
  const _ProviderDashboardHero({
    required this.provider,
    required this.requestCount,
    required this.pendingCount,
    required this.onProfile,
    required this.onSettings,
    required this.onLogout,
  });

  final ServiceProviderModel? provider;
  final int requestCount;
  final int pendingCount;
  final VoidCallback onProfile;
  final VoidCallback onSettings;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final name = provider?.fullName.trim();
    final title = name == null || name.isEmpty
        ? 'Provider dashboard'
        : 'Hi, ${_firstName(name)}';
    final category = provider?.serviceCategoryName.trim();

    return BrandHeader(
      eyebrow: 'Provider workspace',
      title: title,
      subtitle: category == null || category.isEmpty
          ? 'Matching requests workspace'
          : '$category workspace',
      icon: Icons.engineering_rounded,
      gradientColors: BrandColors.providerGradient,
      trailing: _ProviderAvatar(provider: provider),
      actions: [
        _HeroIconButton(
          tooltip: 'Profile',
          icon: Icons.person_rounded,
          onPressed: onProfile,
        ),
        _HeroIconButton(
          tooltip: 'Settings',
          icon: Icons.settings_rounded,
          onPressed: onSettings,
        ),
        _HeroIconButton(
          tooltip: 'Logout',
          icon: Icons.logout_rounded,
          onPressed: onLogout,
        ),
      ],
      pills: [
        BrandHeaderPill(
          icon: Icons.assignment_rounded,
          text: '$requestCount matching request${requestCount == 1 ? '' : 's'}',
        ),
        BrandHeaderPill(
          icon: Icons.local_activity_rounded,
          text: '$pendingCount waiting',
        ),
      ],
    );
  }
}

class _ProviderAvatar extends StatelessWidget {
  const _ProviderAvatar({required this.provider});

  final ServiceProviderModel? provider;

  @override
  Widget build(BuildContext context) {
    final photoUrl = provider?.profilePhotoUrl;

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
      ),
      child: CircleAvatar(
        radius: 27,
        backgroundColor: Colors.white.withValues(alpha: 0.2),
        backgroundImage: photoUrl != null && photoUrl.isNotEmpty
            ? NetworkImage(photoUrl)
            : null,
        child: photoUrl != null && photoUrl.isNotEmpty
            ? null
            : const Icon(
                Icons.engineering_rounded,
                color: Colors.white,
                size: 30,
              ),
      ),
    );
  }
}

class _HeroIconButton extends StatelessWidget {
  const _HeroIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: Colors.white.withValues(alpha: 0.16),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      icon: Icon(icon),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return BrandStatTile(icon: icon, value: value, label: label, color: color);
  }
}

class _ProviderSectionHeader extends StatelessWidget {
  const _ProviderSectionHeader({
    required this.categoryName,
    required this.requestCount,
  });

  final String? categoryName;
  final int requestCount;

  @override
  Widget build(BuildContext context) {
    final cleanCategory = categoryName?.trim();

    return BrandSectionHeader(
      title: 'Request queue',
      subtitle: cleanCategory == null || cleanCategory.isEmpty
          ? 'Matching category requests'
          : cleanCategory,
      trailing: BrandLabel(
        text: '$requestCount total',
        icon: Icons.list_alt_rounded,
      ),
    );
  }
}

int _statusCount(List<ServiceRequestModel> requests, String status) {
  return requests.where((request) => request.status == status).length;
}

String _firstName(String value) {
  return value.split(RegExp(r'\s+')).first;
}
