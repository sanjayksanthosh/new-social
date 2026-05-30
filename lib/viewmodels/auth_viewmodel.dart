import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../services/firebase_service.dart';

class AuthViewModel extends ChangeNotifier {
  bool _isLoading = false;
  String? _error;
  bool _isEmailConfirmed = false;

  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isEmailConfirmed => _isEmailConfirmed;

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String username,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('[Auth] Signing up: email=$email, username=$username');
      await FirebaseService.signUp(
        email: email,
        password: password,
        username: username,
      );
      print('[Auth] Sign up successful');
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e, stackTrace) {
      print('[Auth] ERROR: SignUp failed: ${e.code} - ${e.message}');
      print('[Auth] StackTrace: $stackTrace');
      _error = _friendlyError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e, stackTrace) {
      print('[Auth] ERROR: SignUp failed: $e');
      print('[Auth] StackTrace: $stackTrace');
      _error = 'Something went wrong. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signIn({required String email, required String password}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('[Auth] Signing in: email=$email');
      await FirebaseService.signIn(email: email, password: password);
      print('[Auth] Sign in successful');
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e, stackTrace) {
      print('[Auth] ERROR: SignIn failed: ${e.code} - ${e.message}');
      print('[Auth] StackTrace: $stackTrace');
      _error = _friendlyError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e, stackTrace) {
      print('[Auth] ERROR: SignIn failed: $e');
      print('[Auth] StackTrace: $stackTrace');
      _error = 'Something went wrong. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    try {
      print('[Auth] Signing out');
      await FirebaseService.signOut();
    } catch (e, stackTrace) {
      print('[Auth] ERROR: SignOut failed: $e');
      print('[Auth] StackTrace: $stackTrace');
    }
  }

  Future<bool> resetPassword(String email) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('[Auth] Sending password reset email to $email');
      await FirebaseService.sendPasswordResetEmail(email);
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e, stackTrace) {
      print('[Auth] ERROR: Password reset failed: ${e.code}');
      print('[Auth] StackTrace: $stackTrace');
      _error = _friendlyError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e, stackTrace) {
      print('[Auth] ERROR: Password reset failed: $e');
      print('[Auth] StackTrace: $stackTrace');
      _error = 'Something went wrong. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  String _friendlyError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'The password is too weak. Use at least 6 characters.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Check your connection.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }
}
