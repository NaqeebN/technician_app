import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/constants/demo_accounts.dart';
import '../models/service_provider_model.dart';
import '../presenters/provider_presenter.dart';

class ServiceProviderProvider extends ChangeNotifier {
  ServiceProviderProvider({ProviderPresenter? presenter})
    : _presenter = presenter ?? ProviderPresenter();

  final ProviderPresenter _presenter;
  StreamSubscription<ServiceProviderModel?>? _subscription;

  ServiceProviderModel? _provider;
  bool _isLoading = false;
  String? _error;

  ServiceProviderModel? get provider => _provider;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void watchProvider(String providerId) {
    _subscription?.cancel();

    if (DemoAccounts.isDemoProviderId(providerId)) {
      _provider = DemoAccounts.provider;
      _error = null;
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    _subscription = _presenter
        .watchProvider(providerId)
        .listen(
          (provider) {
            _provider = provider;
            _isLoading = false;
            notifyListeners();
          },
          onError: (Object error) {
            _error = 'Could not load service provider profile.';
            _isLoading = false;
            notifyListeners();
          },
        );
  }

  Future<void> loadProvider(String providerId) async {
    if (DemoAccounts.isDemoProviderId(providerId)) {
      _subscription?.cancel();
      _provider = DemoAccounts.provider;
      _error = null;
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _provider = await _presenter.getProvider(providerId);
    } catch (_) {
      _error = 'Could not load service provider profile.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    _subscription?.cancel();
    _provider = null;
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
