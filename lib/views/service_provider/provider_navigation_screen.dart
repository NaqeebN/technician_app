import 'package:flutter/material.dart';

import '../../widgets/brand_widgets.dart';
import '../../widgets/responsive_layout.dart';
import '../shared/profile_screen.dart';
import '../shared/settings_screen.dart';
import 'provider_dashboard_screen.dart';

class ProviderNavigationScreen extends StatefulWidget {
  const ProviderNavigationScreen({super.key});

  @override
  State<ProviderNavigationScreen> createState() =>
      _ProviderNavigationScreenState();
}

class _ProviderNavigationScreenState extends State<ProviderNavigationScreen> {
  int _selectedIndex = 0;

  void _selectIndex(int index) {
    setState(() => _selectedIndex = index);
  }

  Widget _pageForSelectedIndex() {
    return switch (_selectedIndex) {
      0 => ProviderDashboardScreen(
        onProfile: () => _selectIndex(1),
        onSettings: () => _selectIndex(2),
      ),
      1 => const ProfileScreen(),
      _ => const SettingsScreen(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final selectedPage = _pageForSelectedIndex();

    return ResponsiveLayout(
      phone: Scaffold(
        body: BrandedBackground(child: selectedPage),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _selectIndex,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_rounded),
              label: 'Settings',
            ),
          ],
        ),
      ),
      tablet: Scaffold(
        body: BrandedBackground(
          child: Row(
            children: [
              NavigationRail(
                selectedIndex: _selectedIndex,
                onDestinationSelected: (index) =>
                    setState(() => _selectedIndex = index),
                labelType: NavigationRailLabelType.all,
                leading: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 18),
                  child: BrandMark(showName: false),
                ),
                destinations: const [
                  NavigationRailDestination(
                    icon: Icon(Icons.dashboard_rounded),
                    label: Text('Dashboard'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.person_rounded),
                    label: Text('Profile'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.settings_rounded),
                    label: Text('Settings'),
                  ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: selectedPage),
            ],
          ),
        ),
      ),
    );
  }
}
