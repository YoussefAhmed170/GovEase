import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';
import '../models/booking_model.dart';

class BookingTypeSelector extends StatelessWidget {
  final BookingType selected;
  final ValueChanged<BookingType> onChanged;

  const BookingTypeSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _TypeCard(
              selected: selected == BookingType.ticket,
              icon: Icons.confirmation_number_outlined,
              title: 'تذكرة طابور',
              subtitle: 'انضم لطابور اليوم وتابع دورك مباشرة',
              onTap: () => onChanged(BookingType.ticket),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _TypeCard(
              selected: selected == BookingType.appointment,
              icon: Icons.event_available_outlined,
              title: 'موعد مسبق',
              subtitle: 'اختر يوماً ووقتاً محددين لزيارتك',
              onTap: () => onChanged(BookingType.appointment),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _TypeCard({
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.actionBlue : AppColors.border,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.actionBlue
                        : AppColors.iconBackground,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    size: 20,
                    color: selected ? Colors.white : AppColors.textHint,
                  ),
                ),
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: selected ? AppColors.actionBlue : AppColors.border,
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 11, color: AppColors.textHint),
            ),
          ],
        ),
      ),
    );
  }
}
