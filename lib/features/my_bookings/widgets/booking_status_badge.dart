import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';

class BookingStatusBadge extends StatelessWidget {
  final String status;

  const BookingStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final style = _styleFor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(style.icon, size: 14, color: style.color),
          const SizedBox(width: 4),
          Text(
            style.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: style.color,
            ),
          ),
        ],
      ),
    );
  }

  _BadgeStyle _styleFor(String status) {
    switch (status) {
      case 'waiting':
        return const _BadgeStyle(
          label: 'في الانتظار',
          icon: Icons.access_time_rounded,
          background: AppColors.backWarning,
          color: AppColors.textWarning,
        );
      case 'called':
        return const _BadgeStyle(
          label: 'تم النداء',
          icon: Icons.campaign_outlined,
          background: AppColors.backWarning,
          color: AppColors.textWarning,
        );
      case 'inService':
        return const _BadgeStyle(
          label: 'قيد الخدمة',
          icon: Icons.play_circle_outline_rounded,
          background: AppColors.backInfo,
          color: AppColors.textInfo,
        );
      case 'confirmed':
        return const _BadgeStyle(
          label: 'موعد مؤكد',
          icon: Icons.event_available_rounded,
          background: AppColors.backInfo,
          color: AppColors.textInfo,
        );
      case 'completed':
        return const _BadgeStyle(
          label: 'مكتملة',
          icon: Icons.check_circle_outline_rounded,
          background: AppColors.backSuccess,
          color: AppColors.textSuccess,
        );
      default:
        return const _BadgeStyle(
          label: 'ملغي',
          icon: Icons.cancel_outlined,
          background: AppColors.backNeutral,
          color: AppColors.textHint,
        );
    }
  }
}

class _BadgeStyle {
  final String label;
  final IconData icon;
  final Color background;
  final Color color;

  const _BadgeStyle({
    required this.label,
    required this.icon,
    required this.background,
    required this.color,
  });
}
