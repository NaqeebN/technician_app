import 'package:firebase_messaging/firebase_messaging.dart';

import '../core/constants/app_constants.dart';
import 'firestore_service.dart';

// @pragma('vm:entry-point')
// Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   if (Firebase.apps.isEmpty) {
//     await Firebase.initializeApp(
//       options: DefaultFirebaseOptions.currentPlatform,
//     );
//   }
// }

class NotificationService {
  NotificationService({
    FirebaseMessaging? messaging,
    FirestoreService? firestoreService,
  }) : _messaging = messaging ?? FirebaseMessaging.instance,
       _firestoreService = firestoreService ?? FirestoreService();

  final FirebaseMessaging _messaging;
  final FirestoreService _firestoreService;

  Future<void> initialize() async {
    // FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    await _messaging.requestPermission(alert: true, badge: true, sound: true);
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      // Hook local notification presentation here when the product is ready.
    });
  }

  Future<void> saveTokenForUser({
    required String userId,
    required String role,
  }) async {
    final token = await _messaging.getToken();
    if (token == null) return;

    final collection = role == AppConstants.roleProvider
        ? AppConstants.serviceProvidersCollection
        : AppConstants.usersCollection;

    await _firestoreService.updateFcmToken(
      collection: collection,
      documentId: userId,
      token: token,
    );
  }
}
