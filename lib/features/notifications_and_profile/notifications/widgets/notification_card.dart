import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../notifications_colors.dart';

class NotificationCard extends StatelessWidget {
  final NotificationModel notification;

  const NotificationCard({super.key, required this.notification});

  static const _months = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  IconData get _icon {
    switch (notification.type) {
      case NotificationType.appointmentConfirmed:
        return Icons.event_available_outlined;
      case NotificationType.appointmentRescheduled:
        return Icons.update;
      case NotificationType.documentsReminder:
        return Icons.alarm;
      case NotificationType.ticketBooked:
        return Icons.confirmation_number_outlined;
      case NotificationType.ticketCancelled:
      case NotificationType.appointmentCancelled:
        return Icons.cancel_outlined;
      case NotificationType.queueNear:
      case NotificationType.serviceCompleted:
        return Icons.sync;
    }
  }

  Color get _iconBg {
    switch (notification.type) {
      case NotificationType.appointmentConfirmed:
      case NotificationType.appointmentRescheduled:
        return const Color(0xFFE6E9FB);
      case NotificationType.documentsReminder:
        return const Color(0xFFFDF0C8);
      default:
        return NotificationsColors.iconBg;
    }
  }

  Color get _iconColor {
    switch (notification.type) {
      case NotificationType.appointmentConfirmed:
      case NotificationType.appointmentRescheduled:
        return const Color(0xFF3730A3);
      case NotificationType.documentsReminder:
        return const Color(0xFFB45309);
      default:
        return NotificationsColors.textDark;
    }
  }

  String get _timeText {
    final now = DateTime.now();
    final t = notification.createdAt;
    if (notification.isToday) {
      final diff = now.difference(t);
      if (diff.inMinutes < 1) return 'الآن';
      if (diff.inMinutes < 60) {
        final m = diff.inMinutes;
        if (m == 1) return 'قبل دقيقة';
        if (m == 2) return 'قبل دقيقتين';
        if (m <= 10) return 'قبل $m دقائق';
        return 'قبل $m دقيقة';
      }
      final h = diff.inHours;
      if (h == 1) return 'قبل ساعة';
      if (h == 2) return 'قبل ساعتين';
      if (h <= 10) return 'قبل $h ساعات';
      return 'قبل $h ساعة';
    }
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(t.year, t.month, t.day);
    if (today.difference(day).inDays == 1) return 'أمس';
    return '${t.day} ${_months[t.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_icon, size: 20, color: _iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        notification.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: NotificationsColors.textDark,
                        ),
                      ),
                    ),
                    Text(
                      _timeText,
                      style: const TextStyle(
                        fontSize: 11,
                        color: NotificationsColors.textLight,
                      ),
                    ),
                    if (!notification.isRead) ...[
                      const SizedBox(width: 6),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: NotificationsColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  notification.body,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.6,
                    color: NotificationsColors.textGrey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
