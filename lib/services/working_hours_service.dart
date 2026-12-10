
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/working_hours_model.dart';

class WorkingHoursService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _collection(
    String ownerId,
  ) {
    return _firestore
        .collection('users')
        .doc(ownerId)
        .collection('working_hours');
  }

  Future<void> saveWorkingHours({
    required String ownerId,
    required List<WorkingHoursModel> hours,
  }) async {
    final batch = _firestore.batch();

    for (final item in hours) {
      final ref = _collection(ownerId).doc(item.day);

      batch.set(ref, item.toMap());
    }

    await batch.commit();
  }

  Future<List<WorkingHoursModel>> getWorkingHours(
    String ownerId,
  ) async {
    final snapshot = await _collection(ownerId).get();

    return snapshot.docs
        .map((doc) => WorkingHoursModel.fromMap(doc.data()))
        .toList();
  }

  Stream<List<WorkingHoursModel>> watchWorkingHours(
    String ownerId,
  ) {
    return _collection(ownerId).snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => WorkingHoursModel.fromMap(doc.data()))
          .toList(),
    );
  }
}
