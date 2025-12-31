import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum NotificationType {
  delivered,
  delayed,
  batched,
  inTransit,
  pickup,
}

class NotificationItem {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final DateTime timestamp;
  final bool isRead;
  final String? parcelId;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.timestamp,
    this.isRead = false,
    this.parcelId,
  });
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<NotificationItem> _notifications = [
    NotificationItem(
      id: '1',
      title: 'Parcel Delivered',
      message: 'Your parcel P001 has been successfully delivered to Jane Smith',
      type: NotificationType.delivered,
      timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
      parcelId: 'P001',
    ),
    NotificationItem(
      id: '2',
      title: 'Delivery Delayed',
      message: 'Parcel P002 delivery has been delayed. New ETA: 2:30 PM',
      type: NotificationType.delayed,
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      parcelId: 'P002',
    ),
    NotificationItem(
      id: '3',
      title: 'Parcel Batched',
      message: 'Your parcel P003 has been batched with nearby deliveries. You saved \$5.00!',
      type: NotificationType.batched,
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      parcelId: 'P003',
    ),
    NotificationItem(
      id: '4',
      title: 'In Transit',
      message: 'Parcel P004 is now in transit. Estimated delivery: 1:00 PM',
      type: NotificationType.inTransit,
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
      parcelId: 'P004',
    ),
    NotificationItem(
      id: '5',
      title: 'Pickup Scheduled',
      message: 'Driver will pick up your parcel P005 between 10:00 AM - 11:00 AM',
      type: NotificationType.pickup,
      timestamp: DateTime.now().subtract(const Duration(hours: 5)),
      parcelId: 'P005',
    ),
  ];

  Color _getNotificationColor(NotificationType type) {
    switch (type) {
      case NotificationType.delivered:
        return AppTheme.statusDelivered;
      case NotificationType.delayed:
        return AppTheme.statusDelayed;
      case NotificationType.batched:
        return AppTheme.statusBatched;
      case NotificationType.inTransit:
        return AppTheme.statusInTransit;
      case NotificationType.pickup:
        return AppTheme.statusPending;
    }
  }

  IconData _getNotificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.delivered:
        return Icons.check_circle;
      case NotificationType.delayed:
        return Icons.schedule;
      case NotificationType.batched:
        return Icons.inventory_2;
      case NotificationType.inTransit:
        return Icons.local_shipping;
      case NotificationType.pickup:
        return Icons.inventory_2;
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  void _markAsRead(String id) {
    setState(() {
      final index = _notifications.indexWhere((n) => n.id == id);
      if (index != -1) {
        _notifications[index] = NotificationItem(
          id: _notifications[index].id,
          title: _notifications[index].title,
          message: _notifications[index].message,
          type: _notifications[index].type,
          timestamp: _notifications[index].timestamp,
          isRead: true,
          parcelId: _notifications[index].parcelId,
        );
      }
    });
  }

  void _markAllAsRead() {
    setState(() {
      for (int i = 0; i < _notifications.length; i++) {
        _notifications[i] = NotificationItem(
          id: _notifications[i].id,
          title: _notifications[i].title,
          message: _notifications[i].message,
          type: _notifications[i].type,
          timestamp: _notifications[i].timestamp,
          isRead: true,
          parcelId: _notifications[i].parcelId,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _notifications.where((n) => !n.isRead).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: _markAllAsRead,
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: _notifications.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_none,
                    size: 64,
                    color: AppTheme.textSecondary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No notifications',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'You\'re all caught up!',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              itemCount: _notifications.length,
              padding: const EdgeInsets.all(16),
              itemBuilder: (context, index) {
                final notification = _notifications[index];
                final color = _getNotificationColor(notification.type);
                final icon = _getNotificationIcon(notification.type);

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    onTap: () => _markAsRead(notification.id),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(icon, color: color, size: 24),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        notification.title,
                                        style: TextStyle(
                                          fontWeight: notification.isRead
                                              ? FontWeight.normal
                                              : FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                    if (!notification.isRead)
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: AppTheme.primaryOrange,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  notification.message,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _formatTimestamp(notification.timestamp),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

