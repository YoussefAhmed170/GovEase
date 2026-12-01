import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';

class QueuePositionCard extends StatelessWidget {
  final int peopleAhead;
  final int estimatedWaitMinutes;

  const QueuePositionCard({
    super.key,
    required this.peopleAhead,
    required this.estimatedWaitMinutes,
  });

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
            'موقعك في الطابور',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),

          // Two columns: people ahead | estimated wait
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildPeopleAhead()),
              Container(
                width: 1,
                height: 64,
                color: AppColors.border,
                margin: const EdgeInsets.symmetric(horizontal: 12),
              ),
              Expanded(child: _buildEstimatedWait()),
            ],
          ),

          const SizedBox(height: 16),
          _buildQueueRow(),

          const SizedBox(height: 12),
          const Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 12),

          // Live update line
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.accentTeal,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                'تحديث مباشر · آخر تحديث الآن',
                style: TextStyle(fontSize: 12, color: AppColors.textHint),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPeopleAhead() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'أمامك',
          style: TextStyle(fontSize: 12, color: AppColors.textHint),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '$peopleAhead',
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 6),
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                'أشخاص',
                style: TextStyle(fontSize: 13, color: AppColors.textHint),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEstimatedWait() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'الانتظار التقديري',
          style: TextStyle(fontSize: 12, color: AppColors.textHint),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                '≈',
                style: TextStyle(fontSize: 20, color: AppColors.textHint),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '$estimatedWaitMinutes',
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const Text(
          'دقيقة · تقدير غير مضمون',
          style: TextStyle(fontSize: 11, color: AppColors.textHint),
        ),
      ],
    );
  }

  // Counter icon -> people ahead (max 5) -> "you"
  Widget _buildQueueRow() {
    final int visiblePeople = peopleAhead > 5 ? 5 : peopleAhead;

    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.desktop_windows_outlined,
            size: 16,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 6),
        const Text('–', style: TextStyle(color: AppColors.textHint)),
        const SizedBox(width: 6),
        for (int i = 0; i < visiblePeople; i++) ...[
          Container(
            width: 30,
            height: 30,
            decoration: const BoxDecoration(
              color: Color(0xFFE2E8F0),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              size: 16,
              color: AppColors.textHint,
            ),
          ),
          const SizedBox(width: 6),
        ],
        Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.accentTeal,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Text(
            'أنت',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}
