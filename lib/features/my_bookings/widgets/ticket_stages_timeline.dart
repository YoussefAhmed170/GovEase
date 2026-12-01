import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';

class TicketStagesTimeline extends StatelessWidget {
  final String status; // waiting / called / inService / completed

  const TicketStagesTimeline({super.key, required this.status});

  static const List<String> _labels = [
    'تم الحجز',
    'في الانتظار',
    'تم النداء',
    'قيد الخدمة',
    'اكتملت الخدمة',
  ];

  static const List<String> _hints = [
    '',
    'تابع عدد الأشخاص أمامك، وسنرسل لك تنبيهاً عند اقتراب دورك.',
    'توجّه إلى الشباك المخصص لك.',
    'جاري تنفيذ خدمتك الآن.',
    '',
  ];

  // Index of the current stage (5 = everything is done)
  int get _currentIndex {
    switch (status) {
      case 'waiting':
        return 1;
      case 'called':
        return 2;
      case 'inService':
        return 3;
      case 'completed':
        return 5;
      default:
        return 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'مراحل التذكرة',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          for (int i = 0; i < _labels.length; i++) _buildStage(i),
        ],
      ),
    );
  }

  Widget _buildStage(int index) {
    final bool isDone = index < _currentIndex;
    final bool isCurrent = index == _currentIndex;
    final bool isLast = index == _labels.length - 1;

    final String label = isCurrent
        ? '${_labels[index]} (المرحلة الحالية)'
        : _labels[index];

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Dot + connecting line
          Column(
            children: [
              _buildDot(isDone: isDone, isCurrent: isCurrent),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: isDone ? AppColors.accentTeal : AppColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),

          // Label + hint
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: (isDone || isCurrent)
                          ? FontWeight.w600
                          : FontWeight.normal,
                      color: (isDone || isCurrent)
                          ? AppColors.textPrimary
                          : AppColors.textHint,
                    ),
                  ),
                  if (isCurrent && _hints[index].isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      _hints[index],
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color: AppColors.textHint,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDot({required bool isDone, required bool isCurrent}) {
    if (isDone) {
      return Container(
        width: 22,
        height: 22,
        decoration: const BoxDecoration(
          color: AppColors.accentTeal,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.check, size: 14, color: Colors.white),
      );
    }

    if (isCurrent) {
      return Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.actionBlue, width: 2),
        ),
        child: Center(
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.actionBlue,
              shape: BoxShape.circle,
            ),
          ),
        ),
      );
    }

    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.border, width: 2),
      ),
    );
  }
}
