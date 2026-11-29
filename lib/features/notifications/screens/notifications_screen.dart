import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';

class NotificationsScreen extends StatelessWidget {
  final String currentUserId;
  NotificationsScreen({super.key, required this.currentUserId});

  final NotificationService _notificationService = NotificationService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Adoption Updates & Notifications'),
        backgroundColor: AppColors.primary,
      ),
      body: StreamBuilder<List<NotificationModel>>(
        stream: _notificationService.getUserNotifications(currentUserId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'No new notifications right now! 🐾',
                style: TextStyle(fontSize: 15, color: Colors.grey),
              ),
            );
          }

          final notifications = snapshot.data!;

          return ListView.builder(
            itemCount: notifications.length,
            padding: const EdgeInsets.all(8),
            itemBuilder: (context, index) {
              final notif = notifications[index];
              return Card(
                color: notif.isRead
                    ? Colors.white
                    : const Color(0xFFF7DBA7).withValues(alpha: 0.5),
                elevation: notif.isRead ? 1 : 3,
                margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.primary,
                    child: Icon(Icons.pets, color: Colors.white),
                  ),
                  title: Text(
                    notif.title,
                    style: TextStyle(
                      fontWeight:
                          notif.isRead ? FontWeight.normal : FontWeight.bold,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(notif.message),
                      const SizedBox(height: 6),
                      Text(
                        notif.createdAt.toLocal().toString().split('.')[0],
                        style: const TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                    ],
                  ),
                  onTap: () {
                    if (!notif.isRead) {
                      _notificationService.markAsRead(notif.id);
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}