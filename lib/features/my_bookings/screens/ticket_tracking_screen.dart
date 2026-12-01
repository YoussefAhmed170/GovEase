import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';
import 'package:gov_ease/core/models/ticket_model.dart';
import '../data/bookings_mock_data.dart';
import '../widgets/arrival_tip_card.dart';
import '../widgets/queue_position_card.dart';
import '../widgets/ticket_hero_card.dart';
import '../widgets/ticket_stages_timeline.dart';

class TicketTrackingScreen extends StatelessWidget {
  final TicketModel ticket;

  const TicketTrackingScreen({super.key, required this.ticket});

  bool get _isActive =>
      ticket.status == 'waiting' ||
      ticket.status == 'called' ||
      ticket.status == 'inService';

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: const Text(
            'تتبع التذكرة',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          actions: [
            if (_isActive)
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.refresh_rounded),
              ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              TicketHeroCard(
                ticket: ticket,
                currentlyServing: BookingsMockData.currentlyServing,
              ),
              const SizedBox(height: 16),
              if (_isActive) ...[
                QueuePositionCard(
                  peopleAhead: ticket.peopleAhead,
                  estimatedWaitMinutes: ticket.estimatedWaitMinutes,
                ),
                const SizedBox(height: 16),
                const ArrivalTipCard(
                  distanceText: BookingsMockData.branchDistance,
                ),
                const SizedBox(height: 16),
              ],
              TicketStagesTimeline(status: ticket.status),
              const SizedBox(height: 20),
              if (_isActive) ...[
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: Color(0xFFFECACA)),
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'إلغاء التذكرة',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.science_outlined,
                    size: 14,
                    color: AppColors.textHint,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'تحديثات الطابور محاكاة في هذا النموذج الأولي',
                    style: TextStyle(fontSize: 11, color: AppColors.textHint),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
