import '../models/app_user_model.dart';
import '../services/firestore_service.dart';

class UserPresenter {
  UserPresenter({FirestoreService? firestoreService}) : _firestoreService = firestoreService ?? FirestoreService();

  final FirestoreService _firestoreService;

  Future<AppUserModel?> getUser(String userId) => _firestoreService.getUser(userId);

  Stream<AppUserModel?> watchUser(String userId) => _firestoreService.watchUser(userId);
}
