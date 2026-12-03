import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';
import 'package:gov_ease/features/booking/models/appointment_model.dart';
import 'package:gov_ease/core/utils/app_date_formatter.dart';
import 'booking_status_badge.dart';

class AppointmentBookingCard extends StatelessWidget {
  final AppointmentModel appointment;
  final VoidCallback? onTap;

  const AppointmentBookingCard({
    super.key,
    required this.appointment,
    this.onTap,
  });

  bool get _isUpcoming => appointment.status == 'confirmed';

  @override
  Widget build(BuildContext context) {
    final String dateText = _isUpcoming
        ? '${AppDateFormatter.weekdayDayMonth(appointment.date)} · ${appointment.timeSlot}'
        : '${AppDateFormatter.dayMonthYear(appointment.date)} · ${appointment.timeSlot}';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.calendar_month_outlined,
                  size: 16,
                  color: AppColors.textHint,
                ),
                const SizedBox(width: 6),
                const Text(
                  'موعد مسبق',
                  style: TextStyle(fontSize: 12, color: AppColors.textHint),
                ),
                const Spacer(),
                BookingStatusBadge(status: appointment.status),
              ],
            ),
            const SizedBox(height: 12),

            Text(
              appointment.referenceCode,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),

            Text(
              appointment.serviceName,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              appointment.branchName,
              style: const TextStyle(fontSize: 13, color: AppColors.textHint),
            ),

            const SizedBox(height: 12),
            const Divider(color: AppColors.border, height: 1),
            const SizedBox(height: 12),

            Text(
              dateText,
              style: const TextStyle(fontSize: 12, color: AppColors.textHint),
            ),
          ],
        ),
      ),
    );
  }
}
