import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/demo_accounts.dart';
import '../presenters/auth_presenter.dart';
import '../routes/app_routes.dart';
import '../services/firebase_auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthPresenter? presenter})
    : _presenter = presenter ?? AuthPresenter();

  final AuthPresenter _presenter;

  bool _isInitializing = true;
  bool _isLoading = false;
  String? _error;
  String? _userId;
  String? _role;
  String? _verificationStatus;

  bool get isInitializing => _isInitializing;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get userId => _userId;
  String? get role => _role;
  String? get verificationStatus => _verificationStatus;
  bool get isLoggedIn => _userId != null && _role != null;
  bool get isProvider => _role == AppConstants.roleProvider;
  bool get isUser => _role == AppConstants.roleUser;

  String get destinationRoute {
    if (_userId == null || _role == null) return AppRoutes.roleSelection;
    if (_role == AppConstants.roleUser) return AppRoutes.mainNavigation;
    if (_verificationStatus == AppConstants.verificationApproved) {
      return AppRoutes.providerNavigation;
    }
    if (_verificationStatus == AppConstants.verificationRejected) {
      return AppRoutes.verificationRejected;
    }
    return AppRoutes.verificationPending;
  }

  Future<void> initialize() async {
    _isInitializing = true;
    _error = null;
    notifyListeners();

    try {
      _applyState(await _presenter.resolveCurrentAccount());
    } catch (error) {
      _error = FirebaseAuthService.friendlyMessage(error);
      _clearAccount();
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<bool> login({required String email, required String password}) async {
    if (kDebugMode) {
      final demoLoginHandled = await _tryDemoLogin(
        email: email,
        password: password,
      );
      if (demoLoginHandled) return true;
    }

    return _runAuthAction(() async {
      _applyState(await _presenter.login(email: email, password: password));
    });
  }

  Future<bool> registerUser({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String address,
  }) async {
    return _runAuthAction(() async {
      _applyState(
        await _presenter.registerUser(
          fullName: fullName,
          email: email,
          phone: phone,
          password: password,
          address: address,
        ),
      );
    });
  }

  Future<bool> registerServiceProvider({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String address,
    required String serviceCategoryId,
    required String serviceCategoryName,
    required String experience,
    required String cnic,
    required XFile profilePhoto,
    required PlatformFile verificationDocument,
  }) async {
    return _runAuthAction(() async {
      _applyState(
        await _presenter.registerServiceProvider(
          fullName: fullName,
          email: email,
          phone: phone,
          password: password,
          address: address,
          serviceCategoryId: serviceCategoryId,
          serviceCategoryName: serviceCategoryName,
          experience: experience,
          cnic: cnic,
          profilePhoto: profilePhoto,
          verificationDocument: verificationDocument,
        ),
      );
    });
  }

  Future<void> logout() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _presenter.logout();
      _clearAccount();
    } catch (error) {
      _error = FirebaseAuthService.friendlyMessage(error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<bool> _runAuthAction(Future<void> Function() action) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await action();
      return true;
    } catch (error) {
      _error = FirebaseAuthService.friendlyMessage(error);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> _tryDemoLogin({
    required String email,
    required String password,
  }) {
    if (DemoAccounts.isDemoUserLogin(email: email, password: password)) {
      return _runAuthAction(() async {
        await _presenter.logout();
        _applyState(
          const AuthAccountState(
            userId: DemoAccounts.userId,
            role: AppConstants.roleUser,
          ),
        );
      });
    }

    if (DemoAccounts.isDemoProviderLogin(email: email, password: password)) {
      return _runAuthAction(() async {
        await _presenter.logout();
        _applyState(
          const AuthAccountState(
            userId: DemoAccounts.providerId,
            role: AppConstants.roleProvider,
            verificationStatus: AppConstants.verificationApproved,
          ),
        );
      });
    }

    return Future.value(false);
  }

  void _applyState(AuthAccountState? state) {
    if (state == null) {
      _clearAccount();
      return;
    }
    _userId = state.userId;
    _role = state.role;
    _verificationStatus = state.verificationStatus;
  }

  void _clearAccount() {
    _userId = null;
    _role = null;
    _verificationStatus = null;
  }
}
