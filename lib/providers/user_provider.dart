import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/constants/demo_accounts.dart';
import '../models/app_user_model.dart';
import '../presenters/user_presenter.dart';

class UserProvider extends ChangeNotifier {
  UserProvider({UserPresenter? presenter})
    : _presenter = presenter ?? UserPresenter();

  final UserPresenter _presenter;
  StreamSubscription<AppUserModel?>? _subscription;

  AppUserModel? _user;
  bool _isLoading = false;
  String? _error;

  AppUserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void watchUser(String userId) {
    _subscription?.cancel();

    if (DemoAccounts.isDemoUserId(userId)) {
      _user = DemoAccounts.user;
      _error = null;
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    _subscription = _presenter
        .watchUser(userId)
        .listen(
          (user) {
            _user = user;
            _isLoading = false;
            notifyListeners();
          },
          onError: (Object error) {
            _error = 'Could not load profile. Please try again.';
            _isLoading = false;
            notifyListeners();
          },
        );
  }

  Future<void> loadUser(String userId) async {
    if (DemoAccounts.isDemoUserId(userId)) {
      _subscription?.cancel();
      _user = DemoAccounts.user;
      _error = null;
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _user = await _presenter.getUser(userId);
    } catch (_) {
      _error = 'Could not load profile. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    _subscription?.cancel();
    _user = null;
    _error = null;
    _isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
