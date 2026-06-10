import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_constants.dart';

class VerificationDocumentModel {
  const VerificationDocumentModel({
    required this.id,
    required this.providerId,
    required this.fileName,
    required this.documentUrl,
    required this.uploadedAt,
    this.status = AppConstants.verificationPending,
  });

  final String id;
  final String providerId;
  final String fileName;
  final String documentUrl;
  final String status;
  final DateTime uploadedAt;

  factory VerificationDocumentModel.fromMap(Map<String, dynamic> map) {
    return VerificationDocumentModel(
      id: map['id'] as String? ?? '',
      providerId: map['providerId'] as String? ?? '',
      fileName: map['fileName'] as String? ?? '',
      documentUrl: map['documentUrl'] as String? ?? '',
      status: map['status'] as String? ?? AppConstants.verificationPending,
      uploadedAt: _dateFrom(map['uploadedAt']),
    );
  }

  factory VerificationDocumentModel.fromDocument(DocumentSnapshot<Map<String, dynamic>> document) {
    final data = document.data() ?? {};
    return VerificationDocumentModel.fromMap({...data, 'id': document.id});
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'providerId': providerId,
      'fileName': fileName,
      'documentUrl': documentUrl,
      'status': status,
      'uploadedAt': Timestamp.fromDate(uploadedAt),
    };
  }
}

DateTime _dateFrom(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
  return DateTime.now();
}
