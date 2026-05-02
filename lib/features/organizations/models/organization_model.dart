import 'package:cloud_firestore/cloud_firestore.dart';

class OrganizationModel {
  final String id;
  final String name;
  final GeoPoint? location;
  final String serviceType;
  final int avgServiceTime; // minutes
  final bool isActive;

  const OrganizationModel({
    required this.id,
    required this.name,
    this.location,
    required this.serviceType,
    required this.avgServiceTime,
    this.isActive = true,
  });

  factory OrganizationModel.fromMap(String id, Map<String, dynamic> map) {
    return OrganizationModel(
      id: id,
      name: map['name'] as String? ?? '',
      location: map['location'] as GeoPoint?,
      serviceType: map['serviceType'] as String? ?? '',
      avgServiceTime: map['avgServiceTime'] as int? ?? 15,
      isActive: map['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'location': location,
      'serviceType': serviceType,
      'avgServiceTime': avgServiceTime,
      'isActive': isActive,
    };
  }
}
