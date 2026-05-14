// lib/screens/insurance/insurance_notifications_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/auth_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/loading_widget.dart';
import '../../core/utils/date_formatter.dart';

class InsuranceNotificationsScreen extends StatefulWidget {
  const InsuranceNotificationsScreen({super.key});

  @override
  State<InsuranceNotificationsScreen> createState() => _InsuranceNotificationsScreenState();
}

class _InsuranceNotificationsScreenState extends State<InsuranceNotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthProvider>().currentUser?.uid;
      if (userId != null) {
        context.read<NotificationProvider>().loadNotifications(userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final notificationProvider = context.watch<NotificationProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            onPressed: () {
              final userId = context.read<AuthProvider>().currentUser?.uid;
              if (userId != null) {
                notificationProvider.markAllAsRead(userId);
              }
            },
          )
        ],
      ),
      body: notificationProvider.isLoading
          ? const LoadingWidget(message: 'Loading notifications...')
          : notificationProvider.notifications.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.notifications_none, size: 64, color: AppColors.textSecondary),
                      SizedBox(height: 16),
                      Text('No notifications', style: TextStyle(color: AppColors.textSecondary)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: notificationProvider.notifications.length,
                  itemBuilder: (context, index) {
                    final notif = notificationProvider.notifications[index];
                    return Card(
                      color: notif.isRead ? Colors.white : AppColors.primarySurface,
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: notif.isRead ? Colors.grey.shade200 : AppColors.primary.withValues(alpha: 0.2),
                          child: Icon(Icons.notifications, color: notif.isRead ? Colors.grey : AppColors.primary),
                        ),
                        title: Text(notif.title, style: TextStyle(fontWeight: notif.isRead ? FontWeight.normal : FontWeight.bold)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(notif.message),
                            const SizedBox(height: 4),
                            Text(DateFormatter.formatDateTime(notif.createdAt), style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                          ],
                        ),
                        onTap: () {
                          if (!notif.isRead) {
                            notificationProvider.markAsRead(notif.id);
                          }
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
