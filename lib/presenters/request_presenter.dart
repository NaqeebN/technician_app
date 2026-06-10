import 'package:uuid/uuid.dart';

import '../core/constants/app_constants.dart';
import '../models/app_user_model.dart';
import '../models/service_category_model.dart';
import '../models/service_request_model.dart';
import '../services/firestore_service.dart';

class RequestPresenter {
  RequestPresenter({FirestoreService? firestoreService}) : _firestoreService = firestoreService ?? FirestoreService();

  final FirestoreService _firestoreService;
  final _uuid = const Uuid();

  Stream<List<ServiceRequestModel>> watchUserRequests(String userId) {
    return _firestoreService.watchUserRequests(userId);
  }

  Stream<List<ServiceRequestModel>> watchVisibleProviderRequests({
    required String categoryId,
    required String providerId,
  }) {
    return _firestoreService.watchVisibleProviderRequests(
      categoryId: categoryId,
      providerId: providerId,
    );
  }

  Future<void> createRequest({
    required AppUserModel user,
    required ServiceCategoryModel category,
    required String description,
    String? addressOverride,
  }) {
    final now = DateTime.now();
    final request = ServiceRequestModel(
      id: _uuid.v4(),
      userId: user.id,
      userName: user.fullName,
      userPhone: user.phone,
      userAddress: (addressOverride?.trim().isNotEmpty ?? false) ? addressOverride!.trim() : user.address,
      categoryId: category.id,
      categoryName: category.name,
      description: description.trim(),
      status: AppConstants.requestPending,
      createdAt: now,
      updatedAt: now,
    );

    return _firestoreService.createRequest(request);
  }

  Future<void> acceptRequest({
    required String requestId,
    required String providerId,
  }) {
    return _firestoreService.updateRequestStatus(
      requestId: requestId,
      status: AppConstants.requestAccepted,
      assignedProviderId: providerId,
    );
  }

  Future<void> updateStatus({
    required String requestId,
    required String status,
  }) {
    return _firestoreService.updateRequestStatus(
      requestId: requestId,
      status: status,
    );
  }
}
