import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../models/service_category_model.dart';
import '../presenters/category_presenter.dart';

class CategoryProvider extends ChangeNotifier {
  CategoryProvider({CategoryPresenter? presenter}) : _presenter = presenter ?? CategoryPresenter();

  final CategoryPresenter _presenter;
  StreamSubscription<List<ServiceCategoryModel>>? _subscription;

  List<ServiceCategoryModel> _categories = _fallbackCategories;
  bool _isLoading = false;
  String? _error;

  List<ServiceCategoryModel> get categories => List.unmodifiable(_categories);
  bool get isLoading => _isLoading;
  String? get error => _error;

  static List<ServiceCategoryModel> get _fallbackCategories {
    return AppConstants.defaultCategoryData
        .map(
          (item) => ServiceCategoryModel(
            id: item['id']!,
            name: item['name']!,
            iconName: item['iconName']!,
          ),
        )
        .toList();
  }

  void watchCategories() {
    _subscription?.cancel();
    _isLoading = true;
    _error = null;
    notifyListeners();

    _subscription = _presenter.watchCategories().listen(
      (categories) {
        _categories = categories.isEmpty ? _fallbackCategories : categories;
        _isLoading = false;
        notifyListeners();
      },
      onError: (Object error) {
        _categories = _fallbackCategories;
        _error = 'Using starter categories until Firestore categories are available.';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<void> loadCategories() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final categories = await _presenter.getCategories();
      _categories = categories.isEmpty ? _fallbackCategories : categories;
    } catch (_) {
      _categories = _fallbackCategories;
      _error = 'Using starter categories until Firestore categories are available.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> seedDefaultCategoriesIfEmpty() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _presenter.seedDefaultCategoriesIfEmpty();
      await loadCategories();
    } catch (_) {
      _error = 'Could not seed categories. Check Firestore write permissions.';
      _isLoading = false;
      notifyListeners();
    }
  }

  ServiceCategoryModel? byId(String id) {
    try {
      return _categories.firstWhere((category) => category.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
