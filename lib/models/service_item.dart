import 'package:cloud_firestore/cloud_firestore.dart';

class ServiceItem {
  final String id;
  final String title;
  final String description;
  final String iconKey;
  final String ownerId;
  final DateTime? createdAt;

  const ServiceItem({
    required this.id,
    required this.title,
    required this.description,
    required this.iconKey,
    required this.ownerId,
    this.createdAt,
  });

  factory ServiceItem.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data();
    return ServiceItem(
      id: doc.id,
      title: (d['title'] ?? '') as String,
      description: (d['description'] ?? '') as String,
      iconKey: (d['icon'] ?? 'build') as String,
      ownerId: (d['ownerId'] ?? '') as String,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
