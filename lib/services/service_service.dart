import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/service_model.dart';

class ServiceService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get _items => _db.collection('services');

  Stream<List<ServiceModel>> ownerServices(String uid) =>
      _items.where('ownerId', isEqualTo: uid).snapshots().map(
        (s) => s.docs.map(ServiceModel.fromDoc).toList(),
      );

  Stream<List<ServiceModel>> allServices() =>
      _items.snapshots().map((s) => s.docs.map(ServiceModel.fromDoc).toList());

  Future<void> add({
    required String name, required String description,
    required double price, required int duration, required String ownerId,
  }) async {
    await _items.add({
      'name': name.trim(), 'description': description.trim(),
      'price': price, 'duration': duration, 'ownerId': ownerId,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> update({
    required String id, required String name, required String description,
    required double price, required int duration,
  }) => _items.doc(id).update({
    'name': name.trim(), 'description': description.trim(),
    'price': price, 'duration': duration,
    'updatedAt': FieldValue.serverTimestamp(),
  });

  Future<void> delete(String id) => _items.doc(id).delete();
}
