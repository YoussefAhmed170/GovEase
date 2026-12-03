import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';
import 'package:gov_ease/features/booking/models/ticket_model.dart';
import 'booking_status_badge.dart';

class TicketHeroCard extends StatelessWidget {
  final TicketModel ticket;
  final String currentlyServing;

  const TicketHeroCard({
    super.key,
    required this.ticket,
    required this.currentlyServing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          // Top row: label + status badge
          Row(
            children: [
              const Text(
                'رقم تذكرتك',
                style: TextStyle(fontSize: 13, color: Colors.white70),
              ),
              const Spacer(),
              BookingStatusBadge(status: ticket.status),
            ],
          ),
          const SizedBox(height: 8),

          // Big ticket number
          Text(
            ticket.referenceCode,
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),

          // Service + branch
          Text(
            '${ticket.serviceName} · ${ticket.branchName}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Colors.white70),
          ),

          const SizedBox(height: 16),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 12),

          // Currently serving
          Row(
            children: [
              const Text(
                'يُخدم الآن',
                style: TextStyle(fontSize: 13, color: Colors.white70),
              ),
              const Spacer(),
              Text(
                currentlyServing,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
