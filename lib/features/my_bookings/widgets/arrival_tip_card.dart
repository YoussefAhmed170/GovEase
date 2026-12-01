import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';

class ArrivalTipCard extends StatelessWidget {
  final String? distanceText; // optional, example: '1.2 كم'

  const ArrivalTipCard({super.key, this.distanceText});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.iconBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 18,
                color: AppColors.actionBlue,
              ),
              SizedBox(width: 6),
              Text(
                'متى أتوجّه إلى الفرع؟',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            distanceText == null
                ? 'ننصحك بالوصول عندما يتبقى 3–4 أشخاص أمامك، وسنرسل لك تنبيهاً.'
                : 'ننصحك بالوصول عندما يتبقى 3–4 أشخاص أمامك. '
                      'يبعد الفرع $distanceText عن موقعك، وسنرسل لك تنبيهاً.',
            style: const TextStyle(
              fontSize: 13,
              height: 1.6,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
