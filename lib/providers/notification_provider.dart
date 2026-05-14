// lib/providers/notification_provider.dart
import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationService _service = NotificationService();

  int _unreadCount = 0;
  bool _isLoading = false;
  List<NotificationModel> _notifications = [];

  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  List<NotificationModel> get notifications => _notifications;

  Future<void> loadNotifications(String userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _notifications = await _service.getNotificationsStream(userId).first;
    } catch (_) {
      _notifications = [];
    }
    _isLoading = false;
    notifyListeners();
  }

  Stream<List<NotificationModel>> getNotificationsStream(String userId) =>
      _service.getNotificationsStream(userId);

  Stream<int> getUnreadCountStream(String userId) {
    return _service.getUnreadCountStream(userId).map((count) {
      _unreadCount = count;
      notifyListeners();
      return count;
    });
  }

  Future<void> markAsRead(String notificationId) async {
    await _service.markAsRead(notificationId);
  }

  Future<void> markAllAsRead(String userId) async {
    await _service.markAllAsRead(userId);
    _unreadCount = 0;
    notifyListeners();
  }
}
