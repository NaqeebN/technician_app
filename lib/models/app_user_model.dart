import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_constants.dart';

class AppUserModel {
  const AppUserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.address,
    required this.createdAt,
    this.role = AppConstants.roleUser,
  });

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String address;
  final String role;
  final DateTime createdAt;

  factory AppUserModel.fromMap(Map<String, dynamic> map) {
    return AppUserModel(
      id: map['id'] as String? ?? '',
      fullName: map['fullName'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      address: map['address'] as String? ?? '',
      role: map['role'] as String? ?? AppConstants.roleUser,
      createdAt: _dateFrom(map['createdAt']),
    );
  }

  factory AppUserModel.fromDocument(DocumentSnapshot<Map<String, dynamic>> document) {
    final data = document.data() ?? {};
    return AppUserModel.fromMap({...data, 'id': document.id});
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'address': address,
      'role': role,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  AppUserModel copyWith({
    String? fullName,
    String? phone,
    String? address,
  }) {
    return AppUserModel(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      role: role,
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
