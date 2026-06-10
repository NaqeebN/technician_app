import '../../models/app_user_model.dart';
import '../../models/service_provider_model.dart';
import '../../models/service_request_model.dart';
import 'app_constants.dart';

class DemoAccounts {
  const DemoAccounts._();

  static const userId = 'demo-user';
  static const providerId = 'demo-provider';
  static const userEmail = 'demo.user@technician.test';
  static const providerEmail = 'demo.provider@technician.test';
  static const password = 'password123';

  static bool isDemoUserId(String? value) => value == userId;
  static bool isDemoProviderId(String? value) => value == providerId;

  static bool isDemoUserLogin({
    required String email,
    required String password,
  }) {
    return _normalizeEmail(email) == userEmail &&
        password == DemoAccounts.password;
  }

  static bool isDemoProviderLogin({
    required String email,
    required String password,
  }) {
    return _normalizeEmail(email) == providerEmail &&
        password == DemoAccounts.password;
  }

  static AppUserModel get user {
    return AppUserModel(
      id: userId,
      fullName: 'Demo Customer',
      email: userEmail,
      phone: '+92 300 0000001',
      address: 'House 12, Main Boulevard, Lahore',
      createdAt: DateTime(2026, 1, 1),
    );
  }

  static ServiceProviderModel get provider {
    return ServiceProviderModel(
      id: providerId,
      fullName: 'Demo Plumber',
      email: providerEmail,
      phone: '+92 300 0000002',
      address: 'Workshop 8, Gulberg, Lahore',
      serviceCategoryId: 'plumber',
      serviceCategoryName: 'Plumber',
      experience: '5 years',
      cnic: '00000-0000000-0',
      profilePhotoUrl: '',
      verificationDocumentUrl: '',
      verificationStatus: AppConstants.verificationApproved,
      createdAt: DateTime(2026, 1, 1),
    );
  }

  static final List<ServiceRequestModel> _requests = _initialRequests();

  static List<ServiceRequestModel> requestsForUser(String userId) {
    return _sortedRequests(
      _requests.where((request) => request.userId == userId),
    );
  }

  static List<ServiceRequestModel> requestsForProvider({
    required String categoryId,
    required String providerId,
  }) {
    const visibleStatuses = [
      AppConstants.requestPending,
      AppConstants.requestAccepted,
      AppConstants.requestInProgress,
    ];

    return _sortedRequests(
      _requests.where(
        (request) =>
            request.categoryId == categoryId &&
            visibleStatuses.contains(request.status) &&
            (request.status == AppConstants.requestPending ||
                request.assignedProviderId == providerId),
      ),
    );
  }

  static void addRequest(ServiceRequestModel request) {
    _requests.add(request);
  }

  static bool updateRequest({
    required String requestId,
    required String status,
    String? assignedProviderId,
  }) {
    final index = _requests.indexWhere((request) => request.id == requestId);
    if (index == -1) return false;

    _requests[index] = _requests[index].copyWith(
      status: status,
      assignedProviderId: assignedProviderId,
      updatedAt: DateTime.now(),
    );
    return true;
  }

  static String _normalizeEmail(String value) => value.trim().toLowerCase();

  static List<ServiceRequestModel> _sortedRequests(
    Iterable<ServiceRequestModel> requests,
  ) {
    return requests.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  static List<ServiceRequestModel> _initialRequests() {
    final now = DateTime.now();
    return [
      ServiceRequestModel(
        id: 'demo-request-plumber-pending',
        userId: userId,
        userName: user.fullName,
        userPhone: user.phone,
        userAddress: user.address,
        categoryId: 'plumber',
        categoryName: 'Plumber',
        description: 'Kitchen sink pipe is leaking and needs inspection.',
        status: AppConstants.requestPending,
        createdAt: now.subtract(const Duration(minutes: 45)),
        updatedAt: now.subtract(const Duration(minutes: 45)),
      ),
      ServiceRequestModel(
        id: 'demo-request-plumber-accepted',
        userId: userId,
        userName: user.fullName,
        userPhone: user.phone,
        userAddress: user.address,
        categoryId: 'plumber',
        categoryName: 'Plumber',
        description: 'Bathroom tap replacement scheduled for today.',
        status: AppConstants.requestAccepted,
        assignedProviderId: providerId,
        createdAt: now.subtract(const Duration(hours: 3)),
        updatedAt: now.subtract(const Duration(hours: 2)),
      ),
      ServiceRequestModel(
        id: 'demo-request-electrician-completed',
        userId: userId,
        userName: user.fullName,
        userPhone: user.phone,
        userAddress: user.address,
        categoryId: 'electrician',
        categoryName: 'Electrician',
        description: 'Bedroom light switch replacement completed.',
        status: AppConstants.requestCompleted,
        assignedProviderId: 'demo-electrician',
        createdAt: now.subtract(const Duration(days: 1, hours: 2)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
    ];
  }
}
