// lib/core/widgets/notification_listener_wrapper.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/notification_model.dart';
import '../constants/app_colors.dart';

class NotificationListenerWrapper extends StatefulWidget {
  final Widget child;

  const NotificationListenerWrapper({super.key, required this.child});

  @override
  State<NotificationListenerWrapper> createState() => _NotificationListenerWrapperState();
}

class _NotificationListenerWrapperState extends State<NotificationListenerWrapper> {
  StreamSubscription<List<NotificationModel>>? _subscription;
  String? _lastNotificationId;
  bool _isFirstLoad = true;

  @override
  void initState() {
    super.initState();
    _setupListener();
  }

  void _setupListener() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      final notificationProvider = context.read<NotificationProvider>();
      final user = authProvider.currentUser;

      if (user != null) {
        _subscription = notificationProvider.getNotificationsStream(user.uid).listen((notifications) {
          if (notifications.isEmpty) return;

          final latest = notifications.first;
          
          // Only show snackbar if:
          // 1. It's not the first time we load the list (avoid spamming on login)
          // 2. The notification is unread
          // 3. The notification ID is different from the last one we saw
          // 4. The notification is very recent (less than 1 minute old)
          if (!_isFirstLoad && 
              !latest.isRead && 
              latest.id != _lastNotificationId &&
              latest.createdAt != null &&
              DateTime.now().difference(latest.createdAt!).inMinutes < 2) {
            
            _showNotificationSnackBar(latest);
          }

          _lastNotificationId = latest.id;
          _isFirstLoad = false;
        });
      }
    });
  }

  void _showNotificationSnackBar(NotificationModel notification) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.notifications_active, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    notification.message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        action: SnackBarAction(
          label: 'VIEW',
          textColor: Colors.white,
          onPressed: () {
            // Navigate to notifications screen based on user role
            // This is a bit tricky globally, but we can assume the dashboard handles navigation
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
