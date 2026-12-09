import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Future<UserModel> signUp({
    required String name, required String email,
    required String password, required String role,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(), password: password,
    );
    final user = credential.user;
    if (user == null) throw Exception('Account creation failed.');
    final model = UserModel(
      uid: user.uid, name: name.trim(), email: email.trim(), role: role,
    );
    await _db.collection('users').doc(user.uid).set({
      ...model.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return model;
  }

  Future<UserModel> signIn(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(), password: password,
    );
    final user = credential.user;
    if (user == null) throw Exception('Login failed.');
    final doc = await _db.collection('users').doc(user.uid).get();
    if (!doc.exists || doc.data() == null) {
      await _auth.signOut();
      throw Exception('User profile not found in Firestore.');
    }
    return UserModel.fromMap(user.uid, doc.data()!);
  }

  Future<UserModel?> getProfile(User user) async {
    final doc = await _db.collection('users').doc(user.uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return UserModel.fromMap(user.uid, doc.data()!);
  }

  Future<void> signOut() => _auth.signOut();
}
