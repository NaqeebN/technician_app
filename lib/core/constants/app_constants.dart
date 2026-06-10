import 'package:flutter/material.dart';

class AppConstants {
  const AppConstants._();

  static const appName = 'Technician Anywhere';

  static const roleUser = 'user';
  static const roleProvider = 'provider';

  static const verificationPending = 'pending';
  static const verificationApproved = 'approved';
  static const verificationRejected = 'rejected';

  static const requestPending = 'pending';
  static const requestAccepted = 'accepted';
  static const requestInProgress = 'in_progress';
  static const requestCompleted = 'completed';
  static const requestCancelled = 'cancelled';

  static const usersCollection = 'users';
  static const serviceProvidersCollection = 'service_providers';
  static const serviceCategoriesCollection = 'service_categories';
  static const serviceRequestsCollection = 'service_requests';

  static const defaultCategoryData = [
    {'id': 'maid', 'name': 'Maid', 'iconName': 'cleaning_services'},
    {'id': 'mechanic', 'name': 'Mechanic', 'iconName': 'build'},
    {'id': 'electrician', 'name': 'Electrician', 'iconName': 'bolt'},
    {'id': 'plumber', 'name': 'Plumber', 'iconName': 'plumbing'},
    {'id': 'ac_technician', 'name': 'AC Technician', 'iconName': 'ac_unit'},
    {'id': 'carpenter', 'name': 'Carpenter', 'iconName': 'carpenter'},
    {'id': 'cleaner', 'name': 'Cleaner', 'iconName': 'vacuum'},
    {'id': 'painter', 'name': 'Painter', 'iconName': 'format_paint'},
    {'id': 'other', 'name': 'Other', 'iconName': 'handyman'},
  ];

  static IconData iconForName(String iconName) {
    switch (iconName) {
      case 'cleaning_services':
        return Icons.cleaning_services_rounded;
      case 'build':
        return Icons.build_rounded;
      case 'bolt':
        return Icons.bolt_rounded;
      case 'plumbing':
        return Icons.plumbing_rounded;
      case 'ac_unit':
        return Icons.ac_unit_rounded;
      case 'carpenter':
        return Icons.carpenter_rounded;
      case 'vacuum':
        return Icons.cleaning_services_outlined;
      case 'format_paint':
        return Icons.format_paint_rounded;
      default:
        return Icons.handyman_rounded;
    }
  }

  static String readableStatus(String value) {
    return value
        .split('_')
        .map((word) => word.isEmpty ? word : '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }
}
