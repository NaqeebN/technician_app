import '../models/service_provider_model.dart';
import '../services/firestore_service.dart';

class ProviderPresenter {
  ProviderPresenter({FirestoreService? firestoreService}) : _firestoreService = firestoreService ?? FirestoreService();

  final FirestoreService _firestoreService;

  Future<ServiceProviderModel?> getProvider(String providerId) {
    return _firestoreService.getServiceProvider(providerId);
  }

  Stream<ServiceProviderModel?> watchProvider(String providerId) {
    return _firestoreService.watchServiceProvider(providerId);
  }
}
