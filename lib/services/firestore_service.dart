import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/service_item.dart';

class FirestoreService {
  final CollectionReference<Map<String, dynamic>> _col =
      FirebaseFirestore.instance.collection('services');

  /// READ: live list of the signed-in user's services (newest first).
  Stream<List<ServiceItem>> streamServices(String uid) {
    return _col.where('ownerId', isEqualTo: uid).snapshots().map((snap) {
      final list = snap.docs.map(ServiceItem.fromDoc).toList();
      final now = DateTime.now();
      list.sort((a, b) => (b.createdAt ?? now).compareTo(a.createdAt ?? now));
      return list;
    });
  }

  /// CREATE
  Future<void> addService({
    required String uid,
    required String title,
    required String description,
    required String iconKey,
  }) {
    return _col.add({
      'ownerId': uid,
      'title': title,
      'description': description,
      'icon': iconKey,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// UPDATE
  Future<void> updateService({
    required String id,
    required String title,
    required String description,
    required String iconKey,
  }) {
    return _col.doc(id).update({
      'title': title,
      'description': description,
      'icon': iconKey,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// DELETE
  Future<void> deleteService(String id) => _col.doc(id).delete();
}
