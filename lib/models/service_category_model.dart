import 'package:cloud_firestore/cloud_firestore.dart';

class ServiceCategoryModel {
  const ServiceCategoryModel({
    required this.id,
    required this.name,
    required this.iconName,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String iconName;
  final bool isActive;

  factory ServiceCategoryModel.fromMap(Map<String, dynamic> map) {
    return ServiceCategoryModel(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      iconName: map['iconName'] as String? ?? 'handyman',
      isActive: map['isActive'] as bool? ?? true,
    );
  }

  factory ServiceCategoryModel.fromDocument(DocumentSnapshot<Map<String, dynamic>> document) {
    final data = document.data() ?? {};
    return ServiceCategoryModel.fromMap({...data, 'id': document.id});
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'iconName': iconName,
      'isActive': isActive,
    };
  }
}
