import 'package:flutter/material.dart';
import '../notifications_colors.dart';

class NotificationsHeader extends StatelessWidget {
  final int unreadCount;
  final VoidCallback onMarkAllRead;

  const NotificationsHeader({
    super.key,
    required this.unreadCount,
    required this.onMarkAllRead,
  });

  @override
  Widget build(BuildContext context) {
    final hasUnread = unreadCount > 0;
    final actionColor = hasUnread
        ? NotificationsColors.primary
        : NotificationsColors.textLight;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: NotificationsColors.card,
        border: Border(bottom: BorderSide(color: NotificationsColors.border)),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.maybePop(context),
            child: const Icon(
              Icons.chevron_left,
              color: NotificationsColors.textDark,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'الإشعارات',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: NotificationsColors.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hasUnread ? '$unreadCount غير مقروءة' : 'كل الإشعارات مقروءة',
                  style: const TextStyle(
                    fontSize: 12,
                    color: NotificationsColors.textLight,
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: hasUnread ? onMarkAllRead : null,
            child: Row(
              children: [
                Icon(Icons.done_all, size: 16, color: actionColor),
                const SizedBox(width: 4),
                Text(
                  'تحديد الكل كمقروء',
                  style: TextStyle(fontSize: 12, color: actionColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
