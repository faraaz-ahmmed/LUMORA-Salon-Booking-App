
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._service);

  final AuthService _service;

  User? currentUser;
  UserModel? profile;

  bool isLoading = false;
  bool isCheckingAuth = true;

  String? errorMessage;

  String get userRole => profile?.role ?? 'customer';

  Future<void> checkCurrentUser() async {
    try {
      currentUser = _service.currentUser;

      if (currentUser != null) {
        profile = await _service.getProfile(currentUser!);

        if (profile == null) {
          await _service.signOut();
          currentUser = null;
        }
      }
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isCheckingAuth = false;
      notifyListeners();
    }
  }

  Future<bool> login(
    String email,
    String password,
  ) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      profile = await _service.signIn(email, password);
      currentUser = _service.currentUser;

      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage = switch (e.code) {
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' =>
          'Email or password is incorrect.',
        'invalid-email' => 'Enter a valid email.',
        'user-disabled' => 'This account has been disabled.',
        'too-many-requests' =>
          'Too many attempts. Try again later.',
        'network-request-failed' =>
          'Internet connection problem. Try again.',
        _ => e.message ?? 'Login failed.',
      };

      return false;
    } catch (e) {
      errorMessage = e.toString().replaceFirst(
        'Exception: ',
        '',
      );
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      profile = await _service.signUp(
        name: name,
        email: email,
        password: password,
      );

      // AuthService signup ke baad signOut kar deta hai.
      currentUser = null;

      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage = switch (e.code) {
        'email-already-in-use' =>
          'This email is already registered.',
        'weak-password' =>
          'Password must be at least 6 characters.',
        'invalid-email' => 'Enter a valid email.',
        'network-request-failed' =>
          'Internet connection problem. Try again.',
        _ => e.message ?? 'Signup failed.',
      };

      return false;
    } catch (e) {
      errorMessage = e.toString().replaceFirst(
        'Exception: ',
        '',
      );
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _service.signOut();

    currentUser = null;
    profile = null;

    notifyListeners();
  }
}
