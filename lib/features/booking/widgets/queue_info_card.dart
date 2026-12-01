import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';

class QueueInfoCard extends StatelessWidget {
  final String closingTime;
  final int peopleWaiting;
  final int estimatedWaitMinutes;

  const QueueInfoCard({
    super.key,
    required this.closingTime,
    required this.peopleWaiting,
    required this.estimatedWaitMinutes,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.circle, size: 10, color: Colors.green),
              const SizedBox(width: 6),
              Text(
                'الطابور مفتوح · استقبال التذاكر حتى $closingTime',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSuccess,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _Stat(
                  label: 'في الانتظار الآن',
                  value: '$peopleWaiting شخص',
                ),
              ),
              Expanded(
                child: _Stat(
                  label: 'الانتظار المتوقع',
                  value: '≈ $estimatedWaitMinutes دقيقة',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Row(
            children: [
              Icon(Icons.info_outline, size: 14, color: AppColors.textHint),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'تقدير مبني على متوسط مدة الخدمة، وقد يتغير.',
                  style: TextStyle(fontSize: 11, color: AppColors.textHint),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;

  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textHint),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
