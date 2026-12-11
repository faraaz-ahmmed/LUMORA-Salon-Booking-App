
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Future<UserModel> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    User? user;

    try {
      final credential =
          await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      ).timeout(const Duration(seconds: 20));

      user = credential.user;

      if (user == null) {
        throw Exception('Account creation failed.');
      }

      final model = UserModel(
        uid: user.uid,
        name: name.trim(),
        email: email.trim(),
        role: 'customer',
      );

      await _db.collection('users').doc(user.uid).set({
        ...model.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      }).timeout(const Duration(seconds: 20));

      // Signup ke baad user ko logged out rakhein.
      await _auth.signOut();

      return model;
    } catch (e) {
      // Firestore profile create na ho to incomplete Auth account delete karein.
      if (user != null) {
        try {
          await user.delete();
        } catch (_) {
          await _auth.signOut();
        }
      }

      rethrow;
    }
  }

  Future<UserModel> signIn(
    String email,
    String password,
  ) async {
    final credential =
        await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    ).timeout(const Duration(seconds: 20));

    final user = credential.user;

    if (user == null) {
      throw Exception('Login failed.');
    }

    try {
      final doc = await _db
          .collection('users')
          .doc(user.uid)
          .get()
          .timeout(const Duration(seconds: 20));

      if (!doc.exists || doc.data() == null) {
        throw Exception(
          'User profile not found in Firestore.',
        );
      }

      final data = doc.data()!;

      if (data['role'] != 'customer' &&
          data['role'] != 'owner') {
        throw Exception('Invalid user role.');
      }

      return UserModel.fromMap(user.uid, data);
    } catch (_) {
      await _auth.signOut();
      rethrow;
    }
  }

  Future<UserModel?> getProfile(User user) async {
    final doc = await _db
        .collection('users')
        .doc(user.uid)
        .get()
        .timeout(const Duration(seconds: 20));

    if (!doc.exists || doc.data() == null) {
      return null;
    }

    return UserModel.fromMap(user.uid, doc.data()!);
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
