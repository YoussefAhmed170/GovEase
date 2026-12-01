import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';
import '../models/time_slot_model.dart';

class TimeSlotCard extends StatelessWidget {
  final TimeSlotModel slot;
  final bool isSelected;
  final VoidCallback onTap;

  const TimeSlotCard({
    super.key,
    required this.slot,
    required this.isSelected,
    required this.onTap,
  });

  String get _seatsLabel {
    if (slot.isFull) return 'مكتمل';
    if (slot.isLastSeat) return 'مكان واحد متبقي';
    return '${slot.availableSeats} أماكن';
  }

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor = isSelected
        ? AppColors.actionBlue
        : AppColors.surface;

    final Color timeColor = isSelected
        ? AppColors.surface
        : slot.isFull
        ? AppColors.border
        : AppColors.textPrimary;

    final Color seatsColor = isSelected
        ? AppColors.surface
        : slot.isFull
        ? AppColors.border
        : slot.isLastSeat
        ? AppColors.textWarning
        : AppColors.textHint;

    return GestureDetector(
      onTap: slot.isFull ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.actionBlue : AppColors.border,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              slot.time,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: timeColor,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _seatsLabel,
              style: TextStyle(fontSize: 11, color: seatsColor),
            ),
          ],
        ),
      ),
    );
  }
}
