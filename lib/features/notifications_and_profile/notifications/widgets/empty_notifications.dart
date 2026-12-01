import 'package:flutter/material.dart';
import '../notifications_colors.dart';

class EmptyNotifications extends StatelessWidget {
  const EmptyNotifications({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.only(top: 56, left: 40, right: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: NotificationsColors.iconBg,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.notifications_off_outlined,
                size: 28,
                color: NotificationsColors.textDark,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'لا توجد إشعارات',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: NotificationsColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'ستصلك هنا تأكيدات الحجز وتنبيهات اقتراب دورك وتذكيرات المواعيد.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.6,
                color: NotificationsColors.textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
