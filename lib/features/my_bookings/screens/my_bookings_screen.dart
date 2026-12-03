import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';
import 'package:gov_ease/features/booking/models/appointment_model.dart';
import 'package:gov_ease/features/booking/models/ticket_model.dart';
import '../services/my_bookings_service.dart';
import '../widgets/appointment_booking_card.dart';
import '../widgets/bookings_tab_switcher.dart';
import '../widgets/ticket_booking_card.dart';
import 'appointment_details_screen.dart';
import 'ticket_tracking_screen.dart';

class MyBookingsScreen extends StatefulWidget {
  final VoidCallback? onNewBooking;

  const MyBookingsScreen({super.key, this.onNewBooking});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  final MyBookingsService _service = MyBookingsService();

  int _selectedTab = 0;
  List<TicketModel> _tickets = [];
  List<AppointmentModel> _appointments = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    setState(() {
      _isLoading = _tickets.isEmpty && _appointments.isEmpty;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        _service.getMyTickets(),
        _service.getMyAppointments(),
      ]);

      if (!mounted) return;
      setState(() {
        _tickets = results[0] as List<TicketModel>;
        _appointments = results[1] as List<AppointmentModel>;
        _isLoading = false;
      });
    } on MyBookingsException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'تعذر تحميل حجوزاتك';
        _isLoading = false;
      });
    }
  }

  List<TicketModel> get _activeTickets => _tickets
      .where(
        (t) =>
            t.status == 'waiting' ||
            t.status == 'called' ||
            t.status == 'inService',
      )
      .toList();

  List<AppointmentModel> get _upcomingAppointments => _appointments
      .where((a) => a.status == 'confirmed')
      .toList();

  List<Object> get _pastItems {
    final items = <Object>[
      ..._tickets.where(
        (t) => t.status == 'completed' || t.status == 'cancelled',
      ),
      ..._appointments.where(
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

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 12),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadBookings,
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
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
                    onTap: widget.onNewBooking,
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
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _errorMessage != null
                    ? _buildError()
                    : RefreshIndicator(
                        onRefresh: _loadBookings,
                        child: cards.isEmpty
                            ? LayoutBuilder(
                                builder: (context, constraints) => ListView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  children: [
                                    SizedBox(
                                      height: constraints.maxHeight,
                                      child: const Center(
                                        child: Text(
                                          'لا توجد حجوزات هنا',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: AppColors.textHint,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.separated(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.only(bottom: 16),
                                itemCount: cards.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (_, index) => cards[index],
                              ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
