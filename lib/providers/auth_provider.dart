// lib/providers/auth_provider.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../models/patient_model.dart';
import '../models/hospital_model.dart';
import '../models/insurance_staff_model.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../services/activity_log_service.dart';
import '../core/constants/app_status.dart';

enum AuthState { initial, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final UserService _userService = UserService();
  final ActivityLogService _activityLogService = ActivityLogService();

  AuthState _state = AuthState.initial;
  UserModel? _currentUser;
  PatientModel? _patientProfile;
  HospitalModel? _hospitalProfile;
  InsuranceStaffModel? _insuranceProfile;
  String? _errorMessage;
  bool _isLoading = false;

  AuthState get state => _state;
  UserModel? get currentUser => _currentUser;
  PatientModel? get patientProfile => _patientProfile;
  HospitalModel? get hospitalProfile => _hospitalProfile;
  InsuranceStaffModel? get insuranceProfile => _insuranceProfile;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _state == AuthState.authenticated;
  String? get currentRole => _currentUser?.role;
  String? get currentUserId => _currentUser?.uid;

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  /// Called from splash screen to check auth state
  Future<void> checkAuthState() async {
    _state = AuthState.loading;
    notifyListeners();

    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) {
      _state = AuthState.unauthenticated;
      notifyListeners();
      return;
    }

    await _loadUserProfile(firebaseUser.uid);
  }

  /// Login
  Future<Map<String, dynamic>> login(String email, String password) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final result = await _authService.login(email, password);

      if (result['success'] == true) {
        _currentUser = result['user'] as UserModel;

        // Load role-specific profile — wrapped separately so a Firestore
        // permission error here never blocks navigation or freezes the button.
        try {
          await _loadRoleSpecificProfile(_currentUser!);
        } catch (profileError) {
          // Non-fatal: profile data is optional at login time
          debugPrint('Warning: Could not load role profile: $profileError');
        }

        _state = AuthState.authenticated;

        // Log login activity — also non-fatal
        try {
          await _activityLogService.log(
            userId: _currentUser!.uid,
            userRole: _currentUser!.role,
            action: ActivityAction.userLoggedIn,
            description: '${_currentUser!.fullName} logged in.',
          );
        } catch (_) {}
      } else {
        _errorMessage = result['message'];
        _state = AuthState.error;
      }

      _setLoading(false);
      return result;
    } catch (e) {
      // Catch-all: ensure loading always resets even on unexpected errors
      _errorMessage = 'An unexpected error occurred. Please try again.';
      _state = AuthState.error;
      _setLoading(false);
      return {'success': false, 'message': _errorMessage};
    }
  }

  /// Logout
  Future<void> logout() async {
    await _authService.logout();
    _currentUser = null;
    _patientProfile = null;
    _hospitalProfile = null;
    _insuranceProfile = null;
    _state = AuthState.unauthenticated;
    notifyListeners();
  }

  /// Sign Out (alias)
  Future<void> signOut() => logout();

  /// Load user profile after auth
  Future<void> _loadUserProfile(String uid) async {
    try {
      final user = await _userService.getUserById(uid);
      if (user == null || user.isBlocked) {
        await _authService.logout();
        _state = AuthState.unauthenticated;
      } else {
        _currentUser = user;
        await _loadRoleSpecificProfile(user);
        _state = AuthState.authenticated;
      }
    } catch (_) {
      _state = AuthState.unauthenticated;
    }
    notifyListeners();
  }

  Future<void> _loadRoleSpecificProfile(UserModel user) async {
    if (user.isPatient) {
      _patientProfile = await _userService.getPatientByUserId(user.uid);
    } else if (user.isHospital) {
      _hospitalProfile = await _userService.getHospitalByUserId(user.uid);
    } else if (user.isInsurance) {
      _insuranceProfile = await _userService.getInsuranceStaffByUserId(user.uid);
    }
  }

  /// Update profile image
  Future<void> updateProfileImage(String base64, String type) async {
    if (_currentUser == null) return;
    await _userService.updateProfileImage(_currentUser!.uid, base64, type);
    _currentUser = _currentUser!.copyWith(
      profileImageBase64: base64,
      profileImageType: type,
      profileImageUpdatedAt: DateTime.now(),
    );
    notifyListeners();
  }

  /// Refresh current user
  Future<void> refreshUser() async {
    if (_currentUser == null) return;
    final user = await _userService.getUserById(_currentUser!.uid);
    if (user != null) {
      _currentUser = user;
      await _loadRoleSpecificProfile(user);
      notifyListeners();
    }
  }

  /// Update basic profile fields
  Future<void> updateUserProfile(Map<String, dynamic> data) async {
    if (_currentUser == null) return;
    await _userService.updateUser(_currentUser!.uid, data);
    await refreshUser();
  }

  /// Send password reset email
  Future<Map<String, dynamic>> sendPasswordResetEmail(String email) async {
    return await _authService.sendPasswordResetEmail(email);
  }
}
