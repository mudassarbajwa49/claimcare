// lib/services/admin_user_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../services/notification_service.dart';
import '../services/activity_log_service.dart';
import '../core/constants/app_status.dart';

class AdminUserService {
  final AuthService _authService = AuthService();
  final UserService _userService = UserService();
  final NotificationService _notificationService = NotificationService();
  final ActivityLogService _activityLogService = ActivityLogService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Create a user account for any role
  Future<Map<String, dynamic>> createUser({
    required String adminId,
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String role,
    required String status,
    Map<String, dynamic>? roleSpecificData,
  }) async {
    try {
      // Step 1: Create Firebase Auth user via secondary app
      final authResult = await _authService.createUserWithSecondaryApp(
        email: email,
        password: password,
      );

      if (authResult['success'] != true) {
        return authResult;
      }

      final String uid = authResult['uid'];

      // Step 2: Create user document in Firestore
      final userDoc = {
        'uid': uid,
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'role': role,
        'status': status,
        'profileImageBase64': null,
        'profileImageType': null,
        'createdByAdminId': adminId,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await _userService.createUserDoc(uid, userDoc);

      // Step 3: Create role-specific document
      if (role == UserRole.patient && roleSpecificData != null) {
        final patientDoc = {
          'userId': uid,
          'fullName': fullName,
          'email': email,
          'phone': phone,
          ...roleSpecificData,
          'createdByAdminId': adminId,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        };
        await _userService.createPatientDoc(uid, patientDoc);
      } else if (role == UserRole.hospital && roleSpecificData != null) {
        final hospitalDoc = {
          'userId': uid,
          'email': email,
          'phone': phone,
          'verificationStatus': 'pending',
          ...roleSpecificData,
          'createdByAdminId': adminId,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        };
        await _userService.createHospitalDoc(uid, hospitalDoc);
      } else if (role == UserRole.insurance && roleSpecificData != null) {
        final staffDoc = {
          'userId': uid,
          'fullName': fullName,
          'email': email,
          'phone': phone,
          'verificationStatus': 'pending',
          ...roleSpecificData,
          'createdByAdminId': adminId,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        };
        await _userService.createInsuranceStaffDoc(uid, staffDoc);
      }

      // Step 4: Create welcome notification
      await _notificationService.createNotification(
        userId: uid,
        title: 'Welcome to ClaimCare!',
        message: 'Your account has been created by Admin. Role: ${UserRole.getDisplayName(role)}.',
        type: NotificationType.accountCreated,
      );

      // Step 5: Log activity
      await _activityLogService.log(
        userId: adminId,
        userRole: UserRole.admin,
        action: ActivityAction.adminCreatedUser,
        description: 'Admin created ${UserRole.getDisplayName(role)} account for $fullName ($email)',
      );

      return {'success': true, 'uid': uid, 'message': 'User account created successfully.'};
    } catch (e) {
      return {'success': false, 'message': 'Failed to create user: $e'};
    }
  }

  /// Block a user
  Future<void> blockUser(String adminId, String userId, String fullName) async {
    await _userService.updateUserStatus(userId, UserStatus.blocked);
    await _notificationService.createNotification(
      userId: userId,
      title: 'Account Blocked',
      message: 'Your account has been blocked by Admin. Please contact support.',
      type: NotificationType.accountBlocked,
    );
    await _activityLogService.log(
      userId: adminId,
      userRole: UserRole.admin,
      action: ActivityAction.adminBlockedUser,
      description: 'Admin blocked user: $fullName',
    );
  }

  /// Activate a user
  Future<void> activateUser(String adminId, String userId, String fullName) async {
    await _userService.updateUserStatus(userId, UserStatus.active);
    await _notificationService.createNotification(
      userId: userId,
      title: 'Account Activated',
      message: 'Your account has been activated. You can now login.',
      type: NotificationType.accountActivated,
    );
    await _activityLogService.log(
      userId: adminId,
      userRole: UserRole.admin,
      action: ActivityAction.adminActivatedUser,
      description: 'Admin activated user: $fullName',
    );
  }

  /// Get admin dashboard counts
  Future<Map<String, int>> getDashboardCounts() async {
    try {
      final usersSnap = await _firestore.collection('users').get();
      final users = usersSnap.docs.map((d) => d.data()).toList();

      int patients = 0, hospitals = 0, insurance = 0;
      for (final u in users) {
        final role = u['role'] as String? ?? '';
        if (role == UserRole.patient) {
          patients++;
        } else if (role == UserRole.hospital) {
          hospitals++;
        } else if (role == UserRole.insurance) {
          insurance++;
        }
      }

      return {
        'totalUsers': users.length,
        'patients': patients,
        'hospitals': hospitals,
        'insuranceStaff': insurance,
      };
    } catch (_) {
      return {'totalUsers': 0, 'patients': 0, 'hospitals': 0, 'insuranceStaff': 0};
    }
  }
}
