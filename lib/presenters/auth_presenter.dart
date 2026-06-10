import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/app_constants.dart';
import '../models/app_user_model.dart';
import '../models/service_provider_model.dart';
import '../models/verification_document_model.dart';
import '../services/firebase_auth_service.dart';
import '../services/firebase_storage_service.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';

class AuthAccountState {
  const AuthAccountState({
    required this.userId,
    this.role,
    this.verificationStatus,
  });

  final String userId;
  final String? role;
  final String? verificationStatus;
}

class AuthPresenter {
  AuthPresenter({
    FirebaseAuthService? authService,
    FirestoreService? firestoreService,
    FirebaseStorageService? storageService,
    NotificationService? notificationService,
  })  : _authService = authService ?? FirebaseAuthService(),
        _firestoreService = firestoreService ?? FirestoreService(),
        _storageService = storageService ?? FirebaseStorageService(),
        _notificationService = notificationService ?? NotificationService();

  final FirebaseAuthService _authService;
  final FirestoreService _firestoreService;
  final FirebaseStorageService _storageService;
  final NotificationService _notificationService;
  final _uuid = const Uuid();

  String? get currentUserId => _authService.currentUser?.uid;

  Future<AuthAccountState?> resolveCurrentAccount() async {
    final firebaseUser = _authService.currentUser;
    if (firebaseUser == null) return null;
    return resolveAccount(firebaseUser.uid);
  }

  Future<AuthAccountState> resolveAccount(String userId) async {
    final user = await _firestoreService.getUser(userId);
    if (user != null) {
      return AuthAccountState(userId: userId, role: AppConstants.roleUser);
    }

    final provider = await _firestoreService.getServiceProvider(userId);
    if (provider != null) {
      return AuthAccountState(
        userId: userId,
        role: AppConstants.roleProvider,
        verificationStatus: provider.verificationStatus,
      );
    }

    return AuthAccountState(userId: userId);
  }

  Future<AuthAccountState> login({
    required String email,
    required String password,
  }) async {
    final credential = await _authService.login(email: email, password: password);
    final userId = credential.user!.uid;
    final account = await resolveAccount(userId);
    if (account.role != null) {
      await _notificationService.saveTokenForUser(userId: userId, role: account.role!);
    }
    return account;
  }

  Future<AuthAccountState> registerUser({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String address,
  }) async {
    final credential = await _authService.register(email: email, password: password);
    final userId = credential.user!.uid;
    final user = AppUserModel(
      id: userId,
      fullName: fullName.trim(),
      email: email.trim(),
      phone: phone.trim(),
      address: address.trim(),
      createdAt: DateTime.now(),
    );

    await _firestoreService.setUser(user);
    await _notificationService.saveTokenForUser(userId: userId, role: AppConstants.roleUser);
    return AuthAccountState(userId: userId, role: AppConstants.roleUser);
  }

  Future<AuthAccountState> registerServiceProvider({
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
    final credential = await _authService.register(email: email, password: password);
    final providerId = credential.user!.uid;

    final photoUrl = await _storageService.uploadXFile(
      file: profilePhoto,
      path: 'profile_photos/$providerId/${DateTime.now().millisecondsSinceEpoch}_${profilePhoto.name}',
    );
    final documentUrl = await _storageService.uploadPlatformFile(
      file: verificationDocument,
      path: 'verification_documents/$providerId/${DateTime.now().millisecondsSinceEpoch}_${verificationDocument.name}',
    );

    final provider = ServiceProviderModel(
      id: providerId,
      fullName: fullName.trim(),
      email: email.trim(),
      phone: phone.trim(),
      address: address.trim(),
      serviceCategoryId: serviceCategoryId,
      serviceCategoryName: serviceCategoryName,
      experience: experience.trim(),
      cnic: cnic.trim(),
      profilePhotoUrl: photoUrl,
      verificationDocumentUrl: documentUrl,
      createdAt: DateTime.now(),
    );

    await _firestoreService.setServiceProvider(provider);
    await _firestoreService.createVerificationDocument(
      VerificationDocumentModel(
        id: _uuid.v4(),
        providerId: providerId,
        fileName: verificationDocument.name,
        documentUrl: documentUrl,
        uploadedAt: DateTime.now(),
      ),
    );
    await _notificationService.saveTokenForUser(userId: providerId, role: AppConstants.roleProvider);

    return const AuthAccountState(
      userId: '',
      role: AppConstants.roleProvider,
      verificationStatus: AppConstants.verificationPending,
    ).copyWith(userId: providerId);
  }

  Future<void> logout() => _authService.logout();
}

extension on AuthAccountState {
  AuthAccountState copyWith({
    String? userId,
    String? role,
    String? verificationStatus,
  }) {
    return AuthAccountState(
      userId: userId ?? this.userId,
      role: role ?? this.role,
      verificationStatus: verificationStatus ?? this.verificationStatus,
    );
  }
}
