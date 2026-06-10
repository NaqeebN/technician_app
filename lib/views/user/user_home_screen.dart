import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/responsive_helper.dart';
import '../../providers/category_provider.dart';
import '../../providers/service_request_provider.dart';
import '../../providers/user_provider.dart';
import '../../routes/app_routes.dart';
import '../../widgets/brand_widgets.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/request_card.dart';
import '../../widgets/responsive_layout.dart';
import '../../widgets/service_category_card.dart';

class UserHomeScreen extends StatelessWidget {
  const UserHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    final categoryProvider = context.watch<CategoryProvider>();
    final requestProvider = context.watch<ServiceRequestProvider>();
    final categories = categoryProvider.categories;
    final activeRequests = requestProvider.activeUserRequests;
    final recentActiveRequests = activeRequests.take(2).toList();

    return ResponsivePage(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _UserDashboardHero(
              name: user?.fullName,
              address: user?.address,
              activeCount: activeRequests.length,
              completedCount: requestProvider.historyUserRequests.length,
              categoryCount: categories.length,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
          SliverToBoxAdapter(
            child: _SectionHeader(
              title: 'Active work',
              subtitle: activeRequests.isEmpty
                  ? 'Nothing open right now'
                  : '${activeRequests.length} open request${activeRequests.length == 1 ? '' : 's'}',
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          if (requestProvider.isLoading)
            const SliverToBoxAdapter(
              child: LoadingWidget(message: 'Loading requests'),
            )
          else if (recentActiveRequests.isEmpty)
            const SliverToBoxAdapter(
              child: _InlineEmptyState(
                icon: Icons.assignment_turned_in_rounded,
                title: 'No active work',
                message: 'Open service requests will appear here.',
              ),
            )
          else ...[
            SliverList.separated(
              itemBuilder: (context, index) {
                final request = recentActiveRequests[index];
                return RequestCard(
                  request: request,
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.userRequestDetail,
                    arguments: request,
                  ),
                );
              },
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemCount: recentActiveRequests.length,
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 26)),
          SliverToBoxAdapter(
            child: _SectionHeader(
              title: 'Services',
              subtitle: categoryProvider.isLoading
                  ? 'Loading available services'
                  : '${categories.length} categories ready',
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          if (categoryProvider.isLoading)
            const SliverToBoxAdapter(
              child: LoadingWidget(message: 'Loading categories'),
            )
          else if (categories.isEmpty)
            const SliverToBoxAdapter(
              child: EmptyStateWidget(
                icon: Icons.category_rounded,
                title: 'No categories yet',
                message:
                    'Service categories will appear here when they are added.',
              ),
            )
          else
            SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: ResponsiveHelper.categoryColumnCount(context),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: ResponsiveHelper.isPhone(context)
                    ? 1.03
                    : 1.18,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                final category = categories[index];
                return ServiceCategoryCard(
                  category: category,
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.createRequest,
                    arguments: category,
                  ),
                );
              }, childCount: categories.length),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
        ],
      ),
    );
  }
}

class _UserDashboardHero extends StatelessWidget {
  const _UserDashboardHero({
    required this.name,
    required this.address,
    required this.activeCount,
    required this.completedCount,
    required this.categoryCount,
  });

  final String? name;
  final String? address;
  final int activeCount;
  final int completedCount;
  final int categoryCount;

  @override
  Widget build(BuildContext context) {
    final cleanName = name?.trim();
    final cleanAddress = address?.trim();
    final title = cleanName == null || cleanName.isEmpty
        ? 'Find a technician'
        : 'Hi, ${_firstName(cleanName)}';

    return BrandHeader(
      eyebrow: 'Customer workspace',
      title: title,
      subtitle: 'Home care, repairs, and service requests in one view.',
      icon: Icons.home_repair_service_rounded,
      gradientColors: BrandColors.userGradient,
      pills: [
        if (cleanAddress != null && cleanAddress.isNotEmpty)
          BrandHeaderPill(icon: Icons.place_rounded, text: cleanAddress),
        BrandHeaderPill(
          icon: Icons.pending_actions_rounded,
          text: '$activeCount active',
        ),
        BrandHeaderPill(
          icon: Icons.done_all_rounded,
          text: '$completedCount history',
        ),
        BrandHeaderPill(
          icon: Icons.grid_view_rounded,
          text: '$categoryCount services',
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _InlineEmptyState extends StatelessWidget {
  const _InlineEmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BrandPanel(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          BrandIconTile(icon: icon, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _firstName(String value) {
  return value.split(RegExp(r'\s+')).first;
}
