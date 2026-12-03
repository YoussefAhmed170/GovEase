import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';
import '../data/home_static_data.dart';

class HomeHeader extends StatelessWidget {
  final String fullName;
  final bool hasUnread;
  final VoidCallback? onBellTap;

  const HomeHeader({
    super.key,
    required this.fullName,
    this.hasUnread = false,
    this.onBellTap,
  });

  String get _firstName {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    return parts.isEmpty ? '' : parts.first;
  }

  String get _initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts.first[0];
    return '${parts.first[0]} ${parts.last[0]}';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final date =
        '${homeWeekdays[now.weekday - 1]}، ${now.day} ${homeMonths[now.month - 1]}';
    final greeting = _firstName.isEmpty ? 'أهلاً بك' : 'أهلاً، $_firstName';

    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          child: _initials.isEmpty
              ? const Icon(Icons.person_outline_rounded, color: Colors.white)
              : Text(
                  _initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                date,
                style: const TextStyle(fontSize: 12, color: AppColors.textHint),
              ),
              const SizedBox(height: 2),
              Text(
                greeting,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        InkWell(
          onTap: onBellTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.border.withValues(alpha: 0.6),
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(
                  Icons.notifications_none_rounded,
                  size: 22,
                  color: AppColors.textPrimary,
                ),
                if (hasUnread)
                  Positioned(
                    top: 9,
                    right: 11,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
