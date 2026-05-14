// lib/providers/admin_provider.dart
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/activity_log_model.dart';
import '../services/admin_user_service.dart';
import '../services/user_service.dart';
import '../services/activity_log_service.dart';

class AdminProvider extends ChangeNotifier {
  final AdminUserService _adminUserService = AdminUserService();
  final UserService _userService = UserService();
  final ActivityLogService _activityLogService = ActivityLogService();

  List<UserModel> _users = [];
  List<ActivityLogModel> _logs = [];
  Map<String, int> _dashboardCounts = {};
  bool _isLoading = false;
  String? _error;

  List<UserModel> get users => _users;
  List<ActivityLogModel> get logs => _logs;
  Map<String, int> get dashboardCounts => _dashboardCounts;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  Future<void> loadDashboardCounts() async {
    _dashboardCounts = await _adminUserService.getDashboardCounts();
    notifyListeners();
  }

  Future<void> loadAllUsers() async {
    _setLoading(true);
    _users = await _userService.getAllUsers();
    _setLoading(false);
  }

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
    _setLoading(true);
    final result = await _adminUserService.createUser(
      adminId: adminId,
      fullName: fullName,
      email: email,
      phone: phone,
      password: password,
      role: role,
      status: status,
      roleSpecificData: roleSpecificData,
    );
    _setLoading(false);
    return result;
  }

  Future<void> blockUser(String adminId, String userId, String fullName) async {
    await _adminUserService.blockUser(adminId, userId, fullName);
    await loadAllUsers();
  }

  Future<void> activateUser(String adminId, String userId, String fullName) async {
    await _adminUserService.activateUser(adminId, userId, fullName);
    await loadAllUsers();
  }

  Future<void> loadActivityLogs() async {
    _setLoading(true);
    _logs = await _activityLogService.getLogs();
    _setLoading(false);
  }

  Stream<List<ActivityLogModel>> getLogsStream() =>
      _activityLogService.getLogsStream();
}
