import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/demo_accounts.dart';
import '../models/app_user_model.dart';
import '../models/service_category_model.dart';
import '../models/service_request_model.dart';
import '../presenters/request_presenter.dart';

class ServiceRequestProvider extends ChangeNotifier {
  ServiceRequestProvider({RequestPresenter? presenter})
    : _presenter = presenter ?? RequestPresenter();

  final RequestPresenter _presenter;
  StreamSubscription<List<ServiceRequestModel>>? _userSubscription;
  StreamSubscription<List<ServiceRequestModel>>? _providerSubscription;

  List<ServiceRequestModel> _userRequests = [];
  List<ServiceRequestModel> _providerRequests = [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _error;
  String? _demoUserWatchId;
  String? _demoProviderCategoryId;
  String? _demoProviderWatchId;

  List<ServiceRequestModel> get userRequests =>
      List.unmodifiable(_userRequests);
  List<ServiceRequestModel> get providerRequests =>
      List.unmodifiable(_providerRequests);
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get error => _error;

  List<ServiceRequestModel> get activeUserRequests {
    return _userRequests.where((request) => request.isActive).toList();
  }

  List<ServiceRequestModel> get historyUserRequests {
    return _userRequests.where((request) => !request.isActive).toList();
  }

  void watchUserRequests(String userId) {
    _userSubscription?.cancel();

    if (DemoAccounts.isDemoUserId(userId)) {
      _demoUserWatchId = userId;
      _userRequests = DemoAccounts.requestsForUser(userId);
      _isLoading = false;
      _error = null;
      notifyListeners();
      return;
    }

    _demoUserWatchId = null;
    _isLoading = true;
    _error = null;
    notifyListeners();

    _userSubscription = _presenter
        .watchUserRequests(userId)
        .listen(
          (requests) {
            _userRequests = requests;
            _isLoading = false;
            notifyListeners();
          },
          onError: (Object error) {
            _error = 'Could not load service requests.';
            _isLoading = false;
            notifyListeners();
          },
        );
  }

  void watchProviderRequests({
    required String categoryId,
    required String providerId,
  }) {
    _providerSubscription?.cancel();

    if (DemoAccounts.isDemoProviderId(providerId)) {
      _demoProviderCategoryId = categoryId;
      _demoProviderWatchId = providerId;
      _providerRequests = DemoAccounts.requestsForProvider(
        categoryId: categoryId,
        providerId: providerId,
      );
      _isLoading = false;
      _error = null;
      notifyListeners();
      return;
    }

    _demoProviderCategoryId = null;
    _demoProviderWatchId = null;
    _isLoading = true;
    _error = null;
    notifyListeners();

    _providerSubscription = _presenter
        .watchVisibleProviderRequests(
          categoryId: categoryId,
          providerId: providerId,
        )
        .listen(
          (requests) {
            _providerRequests = requests;
            _isLoading = false;
            notifyListeners();
          },
          onError: (Object error) {
            _error = 'Could not load matching service requests.';
            _isLoading = false;
            notifyListeners();
          },
        );
  }

  Future<bool> createRequest({
    required AppUserModel user,
    required ServiceCategoryModel category,
    required String description,
    String? addressOverride,
  }) async {
    if (DemoAccounts.isDemoUserId(user.id)) {
      return _runDemoMutation(() {
        final now = DateTime.now();
        DemoAccounts.addRequest(
          ServiceRequestModel(
            id: 'demo-request-${now.microsecondsSinceEpoch}',
            userId: user.id,
            userName: user.fullName,
            userPhone: user.phone,
            userAddress: (addressOverride?.trim().isNotEmpty ?? false)
                ? addressOverride!.trim()
                : user.address,
            categoryId: category.id,
            categoryName: category.name,
            description: description.trim(),
            status: AppConstants.requestPending,
            createdAt: now,
            updatedAt: now,
          ),
        );
      });
    }

    return _runMutation(
      () => _presenter.createRequest(
        user: user,
        category: category,
        description: description,
        addressOverride: addressOverride,
      ),
    );
  }

  Future<bool> acceptRequest({
    required String requestId,
    required String providerId,
  }) {
    if (DemoAccounts.isDemoProviderId(providerId)) {
      return _runDemoMutation(
        () => DemoAccounts.updateRequest(
          requestId: requestId,
          status: AppConstants.requestAccepted,
          assignedProviderId: providerId,
        ),
      );
    }

    return _runMutation(
      () => _presenter.acceptRequest(
        requestId: requestId,
        providerId: providerId,
      ),
    );
  }

  Future<bool> startRequest(String requestId) {
    if (_isDemoRequest(requestId)) {
      return _runDemoMutation(
        () => DemoAccounts.updateRequest(
          requestId: requestId,
          status: AppConstants.requestInProgress,
        ),
      );
    }

    return _runMutation(
      () => _presenter.updateStatus(
        requestId: requestId,
        status: AppConstants.requestInProgress,
      ),
    );
  }

  Future<bool> completeRequest(String requestId) {
    if (_isDemoRequest(requestId)) {
      return _runDemoMutation(
        () => DemoAccounts.updateRequest(
          requestId: requestId,
          status: AppConstants.requestCompleted,
        ),
      );
    }

    return _runMutation(
      () => _presenter.updateStatus(
        requestId: requestId,
        status: AppConstants.requestCompleted,
      ),
    );
  }

  Future<bool> cancelRequest(String requestId) {
    if (_isDemoRequest(requestId)) {
      return _runDemoMutation(
        () => DemoAccounts.updateRequest(
          requestId: requestId,
          status: AppConstants.requestCancelled,
        ),
      );
    }

    return _runMutation(
      () => _presenter.updateStatus(
        requestId: requestId,
        status: AppConstants.requestCancelled,
      ),
    );
  }

  void clear() {
    _userSubscription?.cancel();
    _providerSubscription?.cancel();
    _demoUserWatchId = null;
    _demoProviderCategoryId = null;
    _demoProviderWatchId = null;
    _userRequests = [];
    _providerRequests = [];
    _error = null;
    _isLoading = false;
    _isSubmitting = false;
    notifyListeners();
  }

  Future<bool> _runMutation(Future<void> Function() action) async {
    _isSubmitting = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (_) {
      _error = 'Could not save changes. Please try again.';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> _runDemoMutation(VoidCallback action) async {
    _isSubmitting = true;
    _error = null;
    notifyListeners();

    try {
      action();
      _refreshDemoRequests();
      return true;
    } catch (_) {
      _error = 'Could not save changes. Please try again.';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void _refreshDemoRequests() {
    final userId = _demoUserWatchId;
    if (userId != null) {
      _userRequests = DemoAccounts.requestsForUser(userId);
    }

    final providerId = _demoProviderWatchId;
    final categoryId = _demoProviderCategoryId;
    if (providerId != null && categoryId != null) {
      _providerRequests = DemoAccounts.requestsForProvider(
        categoryId: categoryId,
        providerId: providerId,
      );
    }
  }

  bool _isDemoRequest(String requestId) {
    return _userRequests.any((request) => request.id == requestId) ||
        _providerRequests.any((request) => request.id == requestId);
  }

  @override
  void dispose() {
    _userSubscription?.cancel();
    _providerSubscription?.cancel();
    super.dispose();
  }
}
