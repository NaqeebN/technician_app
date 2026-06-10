import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_constants.dart';
import '../models/app_user_model.dart';
import '../models/service_category_model.dart';
import '../models/service_provider_model.dart';
import '../models/service_request_model.dart';
import '../models/verification_document_model.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection(AppConstants.usersCollection);

  CollectionReference<Map<String, dynamic>> get _providers =>
      _firestore.collection(AppConstants.serviceProvidersCollection);

  CollectionReference<Map<String, dynamic>> get _categories =>
      _firestore.collection(AppConstants.serviceCategoriesCollection);

  CollectionReference<Map<String, dynamic>> get _requests =>
      _firestore.collection(AppConstants.serviceRequestsCollection);

  Future<void> setUser(AppUserModel user) {
    return _users.doc(user.id).set(user.toMap());
  }

  Future<AppUserModel?> getUser(String userId) async {
    final doc = await _users.doc(userId).get();
    if (!doc.exists) return null;
    return AppUserModel.fromDocument(doc);
  }

  Stream<AppUserModel?> watchUser(String userId) {
    return _users.doc(userId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return AppUserModel.fromDocument(doc);
    });
  }

  Future<void> setServiceProvider(ServiceProviderModel provider) {
    return _providers.doc(provider.id).set(provider.toMap());
  }

  Future<ServiceProviderModel?> getServiceProvider(String providerId) async {
    final doc = await _providers.doc(providerId).get();
    if (!doc.exists) return null;
    return ServiceProviderModel.fromDocument(doc);
  }

  Stream<ServiceProviderModel?> watchServiceProvider(String providerId) {
    return _providers.doc(providerId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return ServiceProviderModel.fromDocument(doc);
    });
  }

  Future<void> createVerificationDocument(VerificationDocumentModel document) {
    return _providers
        .doc(document.providerId)
        .collection('verification_documents')
        .doc(document.id)
        .set(document.toMap());
  }

  Stream<List<ServiceCategoryModel>> watchCategories() {
    return _categories
        .where('isActive', isEqualTo: true)
        .orderBy('name')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(ServiceCategoryModel.fromDocument).toList());
  }

  Future<List<ServiceCategoryModel>> getCategories() async {
    final snapshot = await _categories.where('isActive', isEqualTo: true).orderBy('name').get();
    return snapshot.docs.map(ServiceCategoryModel.fromDocument).toList();
  }

  Future<void> seedDefaultCategoriesIfEmpty() async {
    final existing = await _categories.limit(1).get();
    if (existing.docs.isNotEmpty) return;

    final batch = _firestore.batch();
    for (final item in AppConstants.defaultCategoryData) {
      final docRef = _categories.doc(item['id']);
      batch.set(docRef, {
        'id': item['id'],
        'name': item['name'],
        'iconName': item['iconName'],
        'isActive': true,
      });
    }
    await batch.commit();
  }

  Future<void> createRequest(ServiceRequestModel request) {
    return _requests.doc(request.id).set(request.toMap());
  }

  Future<ServiceRequestModel?> getRequest(String requestId) async {
    final doc = await _requests.doc(requestId).get();
    if (!doc.exists) return null;
    return ServiceRequestModel.fromDocument(doc);
  }

  Stream<List<ServiceRequestModel>> watchUserRequests(String userId) {
    return _requests
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(ServiceRequestModel.fromDocument).toList());
  }

  Stream<List<ServiceRequestModel>> watchVisibleProviderRequests({
    required String categoryId,
    required String providerId,
  }) {
    const activeStatuses = [
      AppConstants.requestPending,
      AppConstants.requestAccepted,
      AppConstants.requestInProgress,
    ];

    return _requests
        .where('categoryId', isEqualTo: categoryId)
        .where('status', whereIn: activeStatuses)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(ServiceRequestModel.fromDocument)
              .where(
                (request) =>
                    request.status == AppConstants.requestPending ||
                    request.assignedProviderId == providerId,
              )
              .toList(),
        );
  }

  Future<void> updateRequestStatus({
    required String requestId,
    required String status,
    String? assignedProviderId,
  }) {
    final data = <String, dynamic>{
      'status': status,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    };

    if (assignedProviderId != null) {
      data['assignedProviderId'] = assignedProviderId;
    }

    return _requests.doc(requestId).update(data);
  }

  Future<void> updateFcmToken({
    required String collection,
    required String documentId,
    required String token,
  }) {
    return _firestore.collection(collection).doc(documentId).set(
      {
        'fcmToken': token,
        'fcmTokenUpdatedAt': Timestamp.fromDate(DateTime.now()),
      },
      SetOptions(merge: true),
    );
  }
}
