import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/organization_model.dart';
import '../../../core/constants/app_constants.dart';

/// Service for reading and writing organization data from Firestore.
class OrganizationService {
  final FirebaseFirestore _firestore;

  OrganizationService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Returns a stream of all active organizations, ordered by name.
  Stream<List<OrganizationModel>> getOrganizationsStream() {
    return _firestore
        .collection(AppConstants.organizationsCollection)
        .where('isActive', isEqualTo: true)
        .orderBy('name')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return OrganizationModel.fromMap(doc.id, doc.data());
      }).toList();
    });
  }

  /// Fetches a single organization by ID.
  Future<OrganizationModel?> getOrganizationById(String orgId) async {
    final doc =
        await _firestore.collection(AppConstants.organizationsCollection).doc(orgId).get();
    if (!doc.exists || doc.data() == null) return null;
    return OrganizationModel.fromMap(doc.id, doc.data()!);
  }

  /// Creates a new organization document. Returns the document ID.
  Future<String> createOrganization(OrganizationModel org) async {
    final docRef = await _firestore
        .collection(AppConstants.organizationsCollection)
        .add(org.toMap());
    return docRef.id;
  }

  /// Updates an existing organization.
  Future<void> updateOrganization(OrganizationModel org) async {
    await _firestore
        .collection(AppConstants.organizationsCollection)
        .doc(org.id)
        .update(org.toMap());
  }

  /// Soft-deletes an organization by setting `isActive = false`.
  Future<void> deactivateOrganization(String orgId) async {
    await _firestore
        .collection(AppConstants.organizationsCollection)
        .doc(orgId)
        .update({'isActive': false});
  }
}
