import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';
import 'package:gov_ease/features/booking/models/ticket_model.dart';
import 'package:gov_ease/core/utils/app_date_formatter.dart';
import 'booking_status_badge.dart';

class TicketBookingCard extends StatelessWidget {
  final TicketModel ticket;
  final VoidCallback? onTap;

  const TicketBookingCard({super.key, required this.ticket, this.onTap});

  bool get _isActive =>
      ticket.status == 'waiting' ||
      ticket.status == 'called' ||
      ticket.status == 'inService';

  @override
  Widget build(BuildContext context) {
    final Color mainText = _isActive ? Colors.white : AppColors.textPrimary;
    final Color subText = _isActive ? Colors.white70 : AppColors.textHint;
    final Color dividerColor = _isActive ? Colors.white24 : AppColors.border;

    final String dateText = _isActive
        ? '${AppDateFormatter.weekdayDayMonth(ticket.createdAt)} · ${AppDateFormatter.time(ticket.createdAt)}'
        : '${AppDateFormatter.dayMonthYear(ticket.createdAt)} · ${AppDateFormatter.time(ticket.createdAt)}';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _isActive ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: _isActive ? null : Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: type label + status badge
            Row(
              children: [
                Icon(
                  Icons.confirmation_number_outlined,
                  size: 16,
                  color: subText,
                ),
                const SizedBox(width: 6),
                Text(
                  'تذكرة طابور',
                  style: TextStyle(fontSize: 12, color: subText),
                ),
                const Spacer(),
                BookingStatusBadge(status: ticket.status),
              ],
            ),
            const SizedBox(height: 12),

            // Ticket number
            Text(
              ticket.referenceCode,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: mainText,
              ),
            ),
            const SizedBox(height: 8),

            // Service + branch
            Text(
              ticket.serviceName,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: mainText,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              ticket.branchName,
              style: TextStyle(fontSize: 13, color: subText),
            ),

            const SizedBox(height: 12),
            Divider(color: dividerColor, height: 1),
            const SizedBox(height: 12),

            // Bottom row: date + people ahead (active only)
            Row(
              children: [
                Text(dateText, style: TextStyle(fontSize: 12, color: subText)),
                const Spacer(),
                if (_isActive) ...[
                  const Icon(
                    Icons.people_outline_rounded,
                    size: 16,
                    color: AppColors.accentTeal,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'أمامك ${ticket.peopleAhead}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accentTeal,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
