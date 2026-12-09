import 'package:cloud_firestore/cloud_firestore.dart';

class ServiceModel {
  final String id, name, description, ownerId;
  final double price;
  final int duration;

  const ServiceModel({
    required this.id, required this.name, required this.description,
    required this.price, required this.duration, required this.ownerId,
  });

  factory ServiceModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return ServiceModel(
      id: doc.id,
      name: (data['name'] ?? '').toString(),
      description: (data['description'] ?? '').toString(),
      price: (data['price'] as num? ?? 0).toDouble(),
      duration: (data['duration'] as num? ?? 30).toInt(),
      ownerId: (data['ownerId'] ?? '').toString(),
    );
  }
}
