import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';
import 'package:gov_ease/core/models/appointment_model.dart';
import 'package:gov_ease/core/models/ticket_model.dart';
import '../data/bookings_mock_data.dart';
import '../widgets/appointment_booking_card.dart';
import '../widgets/bookings_tab_switcher.dart';
import '../widgets/ticket_booking_card.dart';
import 'appointment_details_screen.dart';
import 'ticket_tracking_screen.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  int _selectedTab = 0;

  List<TicketModel> get _activeTickets => BookingsMockData.tickets
      .where(
        (t) =>
            t.status == 'waiting' ||
            t.status == 'called' ||
            t.status == 'inService',
      )
      .toList();

  List<AppointmentModel> get _upcomingAppointments => BookingsMockData
      .appointments
      .where((a) => a.status == 'confirmed')
      .toList();

  List<Object> get _pastItems {
    final items = <Object>[
      ...BookingsMockData.tickets.where(
        (t) => t.status == 'completed' || t.status == 'cancelled',
      ),
      ...BookingsMockData.appointments.where(
        (a) => a.status == 'completed' || a.status == 'cancelled',
      ),
    ];
    items.sort((a, b) => _dateOf(b).compareTo(_dateOf(a)));
    return items;
  }

  DateTime _dateOf(Object item) {
    if (item is TicketModel) return item.createdAt;
    return (item as AppointmentModel).date;
  }

  List<Widget> _buildCards() {
    switch (_selectedTab) {
      case 0:
        return _activeTickets
            .map(
              (t) => TicketBookingCard(
                ticket: t,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TicketTrackingScreen(ticket: t),
                    ),
                  );
                },
              ),
            )
            .toList();
      case 1:
        return _upcomingAppointments
            .map(
              (a) => AppointmentBookingCard(
                appointment: a,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AppointmentDetailsScreen(appointment: a),
                    ),
                  );
                },
              ),
            )
            .toList();
      default:
        return _pastItems.map<Widget>((item) {
          if (item is TicketModel) {
            return TicketBookingCard(
              ticket: item,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TicketTrackingScreen(ticket: item),
                  ),
                );
              },
            );
          }
          final appointment = item as AppointmentModel;
          return AppointmentBookingCard(
            appointment: appointment,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      AppointmentDetailsScreen(appointment: appointment),
                ),
              );
            },
          );
        }).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cards = _buildCards();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text(
                    'حجوزاتي',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {},
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.iconBackground,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.add,
                            size: 18,
                            color: AppColors.textPrimary,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'حجز جديد',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              BookingsTabSwitcher(
                selectedIndex: _selectedTab,
                counts: [
                  _activeTickets.length,
                  _upcomingAppointments.length,
                  _pastItems.length,
                ],
                onChanged: (index) => setState(() => _selectedTab = index),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: cards.isEmpty
                    ? const Center(
                        child: Text(
                          'لا توجد حجوزات هنا',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textHint,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: cards.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, index) => cards[index],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
