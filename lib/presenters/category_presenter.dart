import '../models/service_category_model.dart';
import '../services/firestore_service.dart';

class CategoryPresenter {
  CategoryPresenter({FirestoreService? firestoreService}) : _firestoreService = firestoreService ?? FirestoreService();

  final FirestoreService _firestoreService;

  Stream<List<ServiceCategoryModel>> watchCategories() => _firestoreService.watchCategories();

  Future<List<ServiceCategoryModel>> getCategories() => _firestoreService.getCategories();

  Future<void> seedDefaultCategoriesIfEmpty() => _firestoreService.seedDefaultCategoriesIfEmpty();
}
