import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/responsive_helper.dart';
import '../../models/service_request_model.dart';
import '../../providers/service_request_provider.dart';
import '../../routes/app_routes.dart';
import '../../widgets/app_header.dart';
import '../../widgets/brand_widgets.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/request_card.dart';

class UserRequestsScreen extends StatelessWidget {
  const UserRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final requestProvider = context.watch<ServiceRequestProvider>();

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: ResponsiveHelper.contentMaxWidth(context),
          ),
          child: DefaultTabController(
            length: 2,
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
                  child: AppHeader(
                    title: 'Your requests',
                    subtitle:
                        'Track active work and review completed requests.',
                    icon: Icons.assignment_rounded,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: BrandPanel(
                    padding: EdgeInsets.zero,
                    child: TabBar(
                      tabs: [
                        Tab(
                          icon: Icon(Icons.pending_actions_rounded),
                          text: 'Active',
                        ),
                        Tab(icon: Icon(Icons.history_rounded), text: 'History'),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: requestProvider.isLoading
                      ? const LoadingWidget(message: 'Loading requests')
                      : TabBarView(
                          children: [
                            _RequestList(
                              requests: requestProvider.activeUserRequests,
                              emptyTitle: 'No active requests',
                              emptyMessage:
                                  'New service requests will appear here.',
                            ),
                            _RequestList(
                              requests: requestProvider.historyUserRequests,
                              emptyTitle: 'No history yet',
                              emptyMessage:
                                  'Completed and cancelled requests will appear here.',
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RequestList extends StatelessWidget {
  const _RequestList({
    required this.requests,
    required this.emptyTitle,
    required this.emptyMessage,
  });

  final List<ServiceRequestModel> requests;
  final String emptyTitle;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (requests.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.assignment_outlined,
        title: emptyTitle,
        message: emptyMessage,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemBuilder: (context, index) {
        final request = requests[index];
        return RequestCard(
          request: request,
          onTap: () => Navigator.pushNamed(
            context,
            AppRoutes.userRequestDetail,
            arguments: request,
          ),
        );
      },
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemCount: requests.length,
    );
  }
}
