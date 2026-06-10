import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/service_provider_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/brand_widgets.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/responsive_layout.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (auth.userId == null) return;
      if (auth.role == AppConstants.roleUser) {
        context.read<UserProvider>().watchUser(auth.userId!);
      } else {
        context.read<ServiceProviderProvider>().watchProvider(auth.userId!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.role == AppConstants.roleProvider) {
      final providerState = context.watch<ServiceProviderProvider>();
      final provider = providerState.provider;
      if (providerState.isLoading && provider == null) {
        return const LoadingWidget(message: 'Loading profile');
      }
      return ResponsivePage(
        child: ListView(
          children: [
            BrandHeader(
              eyebrow: 'Provider profile',
              title: provider?.fullName ?? 'Service Provider',
              subtitle: provider?.serviceCategoryName ?? 'Service provider',
              icon: Icons.engineering_rounded,
              gradientColors: BrandColors.providerGradient,
              trailing: _ProfileAvatar(
                name: provider?.fullName ?? 'P',
                photoUrl: provider?.profilePhotoUrl,
              ),
              pills: [
                BrandHeaderPill(
                  icon: Icons.verified_user_rounded,
                  text: AppConstants.readableStatus(
                    provider?.verificationStatus ?? '',
                  ),
                ),
                BrandHeaderPill(
                  icon: Icons.workspace_premium_rounded,
                  text: provider?.experience ?? 'Experience not set',
                ),
              ],
            ),
            const SizedBox(height: 18),
            _InfoTile(
              icon: Icons.email_rounded,
              label: 'Email',
              value: provider?.email ?? '',
              color: BrandColors.blue,
            ),
            _InfoTile(
              icon: Icons.phone_rounded,
              label: 'Phone',
              value: provider?.phone ?? '',
              color: BrandColors.green,
            ),
            _InfoTile(
              icon: Icons.place_rounded,
              label: 'Address',
              value: provider?.address ?? '',
              color: BrandColors.orange,
            ),
            _InfoTile(
              icon: Icons.workspace_premium_rounded,
              label: 'Experience',
              value: provider?.experience ?? '',
              color: BrandColors.violet,
            ),
            _InfoTile(
              icon: Icons.verified_user_rounded,
              label: 'Verification',
              value: AppConstants.readableStatus(
                provider?.verificationStatus ?? '',
              ),
              color: BrandColors.teal,
            ),
          ],
        ),
      );
    }

    final userState = context.watch<UserProvider>();
    final user = userState.user;
    if (userState.isLoading && user == null) {
      return const LoadingWidget(message: 'Loading profile');
    }

    return ResponsivePage(
      child: ListView(
        children: [
          BrandHeader(
            eyebrow: 'Customer profile',
            title: user?.fullName ?? 'User Profile',
            subtitle: user?.email ?? 'Customer account',
            icon: Icons.person_rounded,
            gradientColors: BrandColors.userGradient,
            trailing: _ProfileAvatar(name: user?.fullName ?? 'U'),
            pills: [
              BrandHeaderPill(
                icon: Icons.phone_rounded,
                text: user?.phone ?? 'Phone not set',
              ),
              BrandHeaderPill(
                icon: Icons.place_rounded,
                text: user?.address ?? 'Address not set',
              ),
            ],
          ),
          const SizedBox(height: 18),
          _InfoTile(
            icon: Icons.email_rounded,
            label: 'Email',
            value: user?.email ?? '',
            color: BrandColors.blue,
          ),
          _InfoTile(
            icon: Icons.phone_rounded,
            label: 'Phone',
            value: user?.phone ?? '',
            color: BrandColors.green,
          ),
          _InfoTile(
            icon: Icons.place_rounded,
            label: 'Address',
            value: user?.address ?? '',
            color: BrandColors.orange,
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: BrandInfoTile(
        icon: icon,
        label: label,
        value: value,
        color: color,
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.name, this.photoUrl});

  final String name;
  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = photoUrl != null && photoUrl!.isNotEmpty;
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'U';

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
      ),
      child: CircleAvatar(
        radius: 28,
        backgroundColor: Colors.white.withValues(alpha: 0.18),
        backgroundImage: hasPhoto ? NetworkImage(photoUrl!) : null,
        child: hasPhoto
            ? null
            : Text(
                initial,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
      ),
    );
  }
}
