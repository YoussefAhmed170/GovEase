import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../notifications_colors.dart';
import '../services/notification_service.dart';
import '../widgets/empty_notifications.dart';
import '../widgets/notification_card.dart';
import '../widgets/notifications_header.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _service = NotificationService();
  late List<NotificationModel> _items;

  @override
  void initState() {
    super.initState();
    _items = _service.getNotifications();
  }

  void _markAllRead() {
    setState(() => _items = _service.markAllAsRead(_items));
  }

  Widget _section(String label, List<NotificationModel> list) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8, right: 4),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: NotificationsColors.textLight,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: NotificationsColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: NotificationsColors.border),
          ),
          child: Column(
            children: [
              for (int i = 0; i < list.length; i++) ...[
                NotificationCard(notification: list[i]),
                if (i < list.length - 1)
                  const Divider(height: 1, color: NotificationsColors.border),
              ],
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = _items.where((n) => n.isToday).toList();
    final previous = _items.where((n) => !n.isToday).toList();
    final unread = _items.where((n) => !n.isRead).length;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: NotificationsColors.background,
        body: SafeArea(
          child: Column(
            children: [
              NotificationsHeader(
                unreadCount: unread,
                onMarkAllRead: _markAllRead,
              ),
              Expanded(
                child: _items.isEmpty
                    ? const EmptyNotifications()
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          if (today.isNotEmpty) _section('اليوم', today),
                          if (today.isNotEmpty && previous.isNotEmpty)
                            const SizedBox(height: 24),
                          if (previous.isNotEmpty) _section('سابقاً', previous),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
