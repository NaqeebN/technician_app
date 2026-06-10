import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_constants.dart';

class ServiceRequestModel {
  const ServiceRequestModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.userAddress,
    required this.categoryId,
    required this.categoryName,
    required this.description,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.assignedProviderId,
  });

  final String id;
  final String userId;
  final String userName;
  final String userPhone;
  final String userAddress;
  final String categoryId;
  final String categoryName;
  final String description;
  final String status;
  final String? assignedProviderId;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isActive {
    return status != AppConstants.requestCompleted && status != AppConstants.requestCancelled;
  }

  factory ServiceRequestModel.fromMap(Map<String, dynamic> map) {
    return ServiceRequestModel(
      id: map['id'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      userName: map['userName'] as String? ?? '',
      userPhone: map['userPhone'] as String? ?? '',
      userAddress: map['userAddress'] as String? ?? '',
      categoryId: map['categoryId'] as String? ?? '',
      categoryName: map['categoryName'] as String? ?? '',
      description: map['description'] as String? ?? '',
      status: map['status'] as String? ?? AppConstants.requestPending,
      assignedProviderId: map['assignedProviderId'] as String?,
      createdAt: _dateFrom(map['createdAt']),
      updatedAt: _dateFrom(map['updatedAt']),
    );
  }

  factory ServiceRequestModel.fromDocument(DocumentSnapshot<Map<String, dynamic>> document) {
    final data = document.data() ?? {};
    return ServiceRequestModel.fromMap({...data, 'id': document.id});
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userPhone': userPhone,
      'userAddress': userAddress,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'description': description,
      'status': status,
      'assignedProviderId': assignedProviderId,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  ServiceRequestModel copyWith({
    String? status,
    String? assignedProviderId,
    DateTime? updatedAt,
  }) {
    return ServiceRequestModel(
      id: id,
      userId: userId,
      userName: userName,
      userPhone: userPhone,
      userAddress: userAddress,
      categoryId: categoryId,
      categoryName: categoryName,
      description: description,
      status: status ?? this.status,
      assignedProviderId: assignedProviderId ?? this.assignedProviderId,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

DateTime _dateFrom(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
  return DateTime.now();
}
