import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';
import 'package:gov_ease/features/booking/models/ticket_model.dart';
import 'package:gov_ease/features/branches/models/branch_model.dart';
import '../services/my_bookings_service.dart';
import '../widgets/arrival_tip_card.dart';
import '../widgets/queue_position_card.dart';
import '../widgets/ticket_hero_card.dart';
import '../widgets/ticket_stages_timeline.dart';

class TicketTrackingScreen extends StatefulWidget {
  final TicketModel ticket;

  const TicketTrackingScreen({super.key, required this.ticket});

  @override
  State<TicketTrackingScreen> createState() => _TicketTrackingScreenState();
}

class _TicketTrackingScreenState extends State<TicketTrackingScreen> {
  final MyBookingsService _service = MyBookingsService();

  late TicketModel ticket = widget.ticket;
  Branch? _branch;
  bool _isRefreshing = false;

  bool get _isActive =>
      ticket.status == 'waiting' ||
      ticket.status == 'called' ||
      ticket.status == 'inService';

  String get _currentlyServing {
    final value = _branch?.currentlyServingTicket ?? '';
    return value.isEmpty ? '—' : value;
  }

  String? get _distanceText {
    final branch = _branch;
    if (branch == null) return null;
    return '${branch.distanceKm} كم';
  }

  @override
  void initState() {
    super.initState();
    _loadBranch();
  }

  Future<void> _loadBranch() async {
    try {
      final branch = await _service.getBranch(ticket.branchId);
      if (!mounted) return;
      setState(() => _branch = branch);
    } catch (_) {}
  }

  Future<void> _refresh() async {
    if (_isRefreshing) return;
    setState(() => _isRefreshing = true);

    try {
      final results = await Future.wait([
        _service.getTicket(ticket.id),
        _service.getBranch(ticket.branchId),
      ]);

      if (!mounted) return;
      setState(() {
        ticket = (results[0] as TicketModel?) ?? ticket;
        _branch = results[1] as Branch?;
        _isRefreshing = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isRefreshing = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('تعذر تحديث التذكرة، حاول مرة أخرى')),
        );
    }
  }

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
                onPressed: _isRefreshing ? null : _refresh,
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
                currentlyServing: _currentlyServing,
              ),
              const SizedBox(height: 16),
              if (_isActive) ...[
                QueuePositionCard(
                  peopleAhead: ticket.peopleAhead,
                  estimatedWaitMinutes: ticket.estimatedWaitMinutes,
                ),
                const SizedBox(height: 16),
                ArrivalTipCard(distanceText: _distanceText),
                const SizedBox(height: 16),
              ],
              if (ticket.status != 'cancelled') ...[
                TicketStagesTimeline(status: ticket.status),
                const SizedBox(height: 20),
              ],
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
