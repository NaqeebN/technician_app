import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_constants.dart';

class ServiceProviderModel {
  const ServiceProviderModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.address,
    required this.serviceCategoryId,
    required this.serviceCategoryName,
    required this.experience,
    required this.cnic,
    required this.profilePhotoUrl,
    required this.verificationDocumentUrl,
    required this.createdAt,
    this.role = AppConstants.roleProvider,
    this.verificationStatus = AppConstants.verificationPending,
  });

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String address;
  final String role;
  final String serviceCategoryId;
  final String serviceCategoryName;
  final String experience;
  final String cnic;
  final String profilePhotoUrl;
  final String verificationDocumentUrl;
  final String verificationStatus;
  final DateTime createdAt;

  bool get isPending => verificationStatus == AppConstants.verificationPending;
  bool get isApproved => verificationStatus == AppConstants.verificationApproved;
  bool get isRejected => verificationStatus == AppConstants.verificationRejected;

  factory ServiceProviderModel.fromMap(Map<String, dynamic> map) {
    return ServiceProviderModel(
      id: map['id'] as String? ?? '',
      fullName: map['fullName'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      address: map['address'] as String? ?? '',
      role: map['role'] as String? ?? AppConstants.roleProvider,
      serviceCategoryId: map['serviceCategoryId'] as String? ?? '',
      serviceCategoryName: map['serviceCategoryName'] as String? ?? '',
      experience: map['experience'] as String? ?? '',
      cnic: map['cnic'] as String? ?? '',
      profilePhotoUrl: map['profilePhotoUrl'] as String? ?? '',
      verificationDocumentUrl: map['verificationDocumentUrl'] as String? ?? '',
      verificationStatus: map['verificationStatus'] as String? ?? AppConstants.verificationPending,
      createdAt: _dateFrom(map['createdAt']),
    );
  }

  factory ServiceProviderModel.fromDocument(DocumentSnapshot<Map<String, dynamic>> document) {
    final data = document.data() ?? {};
    return ServiceProviderModel.fromMap({...data, 'id': document.id});
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'address': address,
      'role': role,
      'serviceCategoryId': serviceCategoryId,
      'serviceCategoryName': serviceCategoryName,
      'experience': experience,
      'cnic': cnic,
      'profilePhotoUrl': profilePhotoUrl,
      'verificationDocumentUrl': verificationDocumentUrl,
      'verificationStatus': verificationStatus,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  ServiceProviderModel copyWith({
    String? fullName,
    String? phone,
    String? address,
    String? serviceCategoryId,
    String? serviceCategoryName,
    String? experience,
    String? cnic,
    String? profilePhotoUrl,
    String? verificationDocumentUrl,
    String? verificationStatus,
  }) {
    return ServiceProviderModel(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      role: role,
      serviceCategoryId: serviceCategoryId ?? this.serviceCategoryId,
      serviceCategoryName: serviceCategoryName ?? this.serviceCategoryName,
      experience: experience ?? this.experience,
      cnic: cnic ?? this.cnic,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
      verificationDocumentUrl: verificationDocumentUrl ?? this.verificationDocumentUrl,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      createdAt: createdAt,
    );
  }
}

DateTime _dateFrom(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
  return DateTime.now();
}
