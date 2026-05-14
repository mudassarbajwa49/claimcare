// lib/services/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/user_model.dart';
import '../core/constants/app_status.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Secondary Firebase app for creating users without signing out admin
  FirebaseApp? _secondaryApp;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  /// Login with email and password
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final user = credential.user;
      if (user == null) {
        return {'success': false, 'message': 'Login failed. Please try again.'};
      }

      // Fetch user profile from Firestore
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (!doc.exists) {
        await _auth.signOut();
        return {
          'success': false,
          'message': 'No user profile found. Please contact Admin.',
        };
      }

      final userModel = UserModel.fromMap(doc.data()!, doc.id);

      // Check if blocked
      if (userModel.status == UserStatus.blocked) {
        await _auth.signOut();
        return {
          'success': false,
          'message': 'This account has been blocked. Please contact Admin.',
        };
      }

      return {
        'success': true,
        'user': userModel,
        'message': 'Login successful. Welcome to your dashboard.',
      };
    } on FirebaseAuthException catch (e) {
      return {'success': false, 'message': _getAuthErrorMessage(e.code)};
    } catch (e) {
      print('Auth Error: $e');
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  /// Logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  /// Send password reset email
  Future<Map<String, dynamic>> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return {
        'success': true,
        'message': 'If an account exists for this email, a reset link has been sent.',
      };
    } on FirebaseAuthException catch (e) {
      return {'success': false, 'message': _getAuthErrorMessage(e.code)};
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to send reset email. Please try again.',
      };
    }
  }

  /// Create a new user using a secondary Firebase app instance.
  /// This keeps the Admin logged in on the primary app.
  Future<Map<String, dynamic>> createUserWithSecondaryApp({
    required String email,
    required String password,
  }) async {
    try {
      // Initialize secondary app if not already done
      _secondaryApp ??= await _initSecondaryApp();

      final secondaryAuth = FirebaseAuth.instanceFor(app: _secondaryApp!);

      final credential = await secondaryAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final newUser = credential.user;
      if (newUser == null) {
        return {'success': false, 'message': 'Failed to create user account.'};
      }

      final uid = newUser.uid;

      // Sign out from secondary app immediately
      await secondaryAuth.signOut();

      return {'success': true, 'uid': uid};
    } on FirebaseAuthException catch (e) {
      return {'success': false, 'message': _getAuthErrorMessage(e.code)};
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to create user. Please try again.',
      };
    }
  }

  Future<FirebaseApp> _initSecondaryApp() async {
    // Check if already initialized
    try {
      return Firebase.app('secondaryApp');
    } catch (_) {
      // Get options from primary app
      final primaryOptions = Firebase.app().options;
      return Firebase.initializeApp(
        name: 'secondaryApp',
        options: primaryOptions,
      );
    }
  }

  /// Fetch user profile from Firestore
  Future<UserModel?> getUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (!doc.exists) return null;
      return UserModel.fromMap(doc.data()!, doc.id);
    } catch (_) {
      return null;
    }
  }

  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid-email':
        return 'Invalid email or password. Please try again.';
      case 'user-disabled':
        return 'This account has been blocked. Please contact Admin.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      default:
        return 'An error occurred. Please try again.';
    }
  }
}
