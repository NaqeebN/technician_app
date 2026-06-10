import 'package:flutter/material.dart';

import '../models/service_category_model.dart';
import '../models/service_request_model.dart';
import '../views/auth/login_screen.dart';
import '../views/auth/provider_register_screen.dart';
import '../views/auth/role_selection_screen.dart';
import '../views/auth/user_register_screen.dart';
import '../views/service_provider/provider_dashboard_screen.dart';
import '../views/service_provider/provider_navigation_screen.dart';
import '../views/service_provider/provider_request_detail_screen.dart';
import '../views/service_provider/verification_pending_screen.dart';
import '../views/service_provider/verification_rejected_screen.dart';
import '../views/shared/main_navigation_screen.dart';
import '../views/shared/profile_screen.dart';
import '../views/shared/settings_screen.dart';
import '../views/splash/splash_screen.dart';
import '../views/user/create_request_screen.dart';
import '../views/user/user_request_detail_screen.dart';
import '../widgets/brand_widgets.dart';

class AppRoutes {
  const AppRoutes._();

  static const splash = '/';
  static const roleSelection = '/role-selection';
  static const login = '/login';
  static const userRegister = '/register/user';
  static const providerRegister = '/register/provider';
  static const mainNavigation = '/main';
  static const providerNavigation = '/provider/main';
  static const createRequest = '/user/create-request';
  static const userRequestDetail = '/user/request-detail';
  static const providerDashboard = '/provider/dashboard';
  static const providerRequestDetail = '/provider/request-detail';
  static const verificationPending = '/provider/verification-pending';
  static const verificationRejected = '/provider/verification-rejected';
  static const profile = '/profile';
  static const settingss = '/settings';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    return MaterialPageRoute(
      settings: settings,
      builder: (context) {
        switch (settings.name) {
          case splash:
            return const SplashScreen();
          case roleSelection:
            return const RoleSelectionScreen();
          case login:
            return const LoginScreen();
          case userRegister:
            return const UserRegisterScreen();
          case providerRegister:
            return const ProviderRegisterScreen();
          case mainNavigation:
            return const MainNavigationScreen();
          case providerNavigation:
            return const ProviderNavigationScreen();
          case createRequest:
            return CreateRequestScreen(
              category: settings.arguments as ServiceCategoryModel?,
            );
          case userRequestDetail:
            return UserRequestDetailScreen(
              request: settings.arguments as ServiceRequestModel?,
            );
          case providerDashboard:
            return const ProviderDashboardScreen();
          case providerRequestDetail:
            return ProviderRequestDetailScreen(
              request: settings.arguments as ServiceRequestModel?,
            );
          case verificationPending:
            return const VerificationPendingScreen();
          case verificationRejected:
            return const VerificationRejectedScreen();
          case profile:
            return const BrandedScaffold(
              appBar: _SimpleAppBar(title: 'Profile'),
              body: ProfileScreen(),
            );
          case settingss:
            return const BrandedScaffold(
              appBar: _SimpleAppBar(title: 'Settings'),
              body: SettingsScreen(),
            );
          default:
            return const RoleSelectionScreen();
        }
      },
    );
  }
}

class _SimpleAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _SimpleAppBar({required this.title});

  final String title;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BrandMark(showName: false),
          const SizedBox(width: 10),
          Text(title),
        ],
      ),
    );
  }
}
