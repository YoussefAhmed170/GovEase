import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gov_ease/core/app_routes.dart';
import 'package:gov_ease/core/constants/app_colors.dart';
import 'package:gov_ease/features/booking/models/appointment_model.dart';
import 'package:gov_ease/features/booking/models/ticket_model.dart';
import 'package:gov_ease/features/branches/data/branch_service.dart';
import 'package:gov_ease/features/branches/models/branch_model.dart';
import 'package:gov_ease/features/branches/screens/branch_details_screen.dart';
import 'package:gov_ease/features/my_bookings/screens/appointment_details_screen.dart';
import 'package:gov_ease/features/my_bookings/screens/ticket_tracking_screen.dart';
import 'package:gov_ease/features/my_bookings/services/my_bookings_service.dart';
import 'package:gov_ease/features/notifications_and_profile/notifications/screens/notifications_screen.dart';
import 'package:gov_ease/features/notifications_and_profile/notifications/services/notification_service.dart';
import 'package:gov_ease/features/services/data/services_repository.dart';
import 'package:gov_ease/features/services/models/service_model.dart';
import 'package:gov_ease/features/services/screens/service_details_screen.dart';
import '../data/home_static_data.dart';
import '../widgets/active_ticket_card.dart';
import '../widgets/category_grid.dart';
import '../widgets/home_header.dart';
import '../widgets/home_section_header.dart';
import '../widgets/nearby_branches_list.dart';
import '../widgets/next_appointment_card.dart';
import '../widgets/popular_services_list.dart';
import '../widgets/quick_action_card.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onOpenServices;
  final VoidCallback? onOpenBookings;

  const HomeScreen({super.key, this.onOpenServices, this.onOpenBookings});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MyBookingsService _bookingsService = MyBookingsService();
  final BranchService _branchService = BranchService();

  bool _ticketLoading = true;
  bool _appointmentLoading = true;
  bool _branchesLoading = true;
  bool _popularLoading = true;
  bool _hasUnread = false;
  TicketModel? _ticket;
  AppointmentModel? _appointment;
  List<Branch> _branches = [];
  List<ServiceModel> _popular = [];

  static const _activeStatuses = {'waiting', 'called', 'inService'};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() {
    return Future.wait([
      _loadTicket(),
      _loadAppointment(),
      _loadBranches(),
      _loadPopularServices(),
      _loadUnread(),
    ]);
  }

  Future<void> _loadUnread() async {
    bool hasUnread;
    try {
      hasUnread = await NotificationService().hasUnread();
    } catch (_) {
      hasUnread = false;
    }
    if (!mounted) return;
    setState(() => _hasUnread = hasUnread);
  }

  void _openNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NotificationsScreen()),
    ).then((_) => _loadUnread());
  }

  Future<void> _loadPopularServices() async {
    List<ServiceModel> popular;
    try {
      final all = await ServicesRepository().getServices();
      popular = [];
      for (final name in homePopularServiceNames) {
        final match = all.where((s) => s.name == name).firstOrNull;
        if (match != null) popular.add(match);
      }
      for (final service in all) {
        if (popular.length >= homePopularServiceNames.length) break;
        if (!popular.contains(service)) popular.add(service);
      }
    } catch (_) {
      popular = [];
    }
    if (!mounted) return;
    setState(() {
      _popular = popular;
      _popularLoading = false;
    });
  }

  void _openService(ServiceModel service) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ServiceDetailsScreen(service: service)),
    );
  }

  Future<void> _loadTicket() async {
    TicketModel? ticket;
    try {
      final tickets = await _bookingsService.getMyTickets();
      ticket = tickets
          .where((t) => _activeStatuses.contains(t.status))
          .firstOrNull;
    } catch (_) {
      ticket = null;
    }
    if (!mounted) return;
    setState(() {
      _ticket = ticket;
      _ticketLoading = false;
    });
  }

  Future<void> _loadAppointment() async {
    AppointmentModel? appointment;
    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final appointments = await _bookingsService.getMyAppointments();
      appointment = appointments
          .where((a) => a.status == 'confirmed' && !a.date.isBefore(today))
          .firstOrNull;
    } catch (_) {
      appointment = null;
    }
    if (!mounted) return;
    setState(() {
      _appointment = appointment;
      _appointmentLoading = false;
    });
  }

  Future<void> _loadBranches() async {
    List<Branch> branches;
    try {
      final all = await _branchService.getBranches();
      all.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
      branches = all.take(2).toList();
    } catch (_) {
      branches = [];
    }
    if (!mounted) return;
    setState(() {
      _branches = branches;
      _branchesLoading = false;
    });
  }

  String get _userName {
    final user = FirebaseAuth.instance.currentUser;
    final displayName = user?.displayName?.trim() ?? '';
    if (displayName.isNotEmpty) return displayName;
    final email = user?.email ?? '';
    return email.contains('@') ? email.split('@').first : email;
  }

  void _openTicket(TicketModel ticket) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TicketTrackingScreen(ticket: ticket)),
    ).then((_) => _load());
  }

  void _openAppointment(AppointmentModel appointment) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AppointmentDetailsScreen(appointment: appointment),
      ),
    ).then((_) => _load());
  }

  void _openBranch(Branch branch) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => BranchDetailsScreen(branch: branch)),
    );
  }

  Widget _placeholder(double height) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: AppColors.backNeutral,
        borderRadius: BorderRadius.circular(18),
      ),
    );
  }

  Widget _searchBar() {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: widget.onOpenServices,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
          ),
          child: const Row(
            children: [
              Icon(Icons.search_rounded, color: AppColors.textHint),
              SizedBox(width: 10),
              Text(
                'ابحث عن خدمة، مثل: جواز سفر',
                style: TextStyle(fontSize: 14, color: AppColors.textHint),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ticket = _ticket;
    final appointment = _appointment;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                HomeHeader(
                  fullName: _userName,
                  hasUnread: _hasUnread,
                  onBellTap: _openNotifications,
                ),
                const SizedBox(height: 20),
                _searchBar(),
                if (_ticketLoading) ...[
                  const SizedBox(height: 20),
                  _placeholder(190),
                ] else if (ticket != null) ...[
                  const SizedBox(height: 20),
                  ActiveTicketCard(
                    ticket: ticket,
                    onTap: () => _openTicket(ticket),
                  ),
                ],
                const SizedBox(height: 20),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: QuickActionCard(
                          title: 'احجز تذكرة طابور',
                          subtitle: 'انضم لطابور اليوم عن بعد',
                          icon: Icons.confirmation_number_outlined,
                          highlighted: true,
                          onTap: widget.onOpenServices,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: QuickActionCard(
                          title: 'حدّد موعداً',
                          subtitle: 'اختر اليوم والوقت المناسبين',
                          icon: Icons.edit_calendar_outlined,
                          onTap: widget.onOpenServices,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_appointmentLoading || appointment != null) ...[
                  HomeSectionHeader(
                    title: 'موعدك القادم',
                    actionText: 'كل الحجوزات',
                    onAction: widget.onOpenBookings,
                  ),
                  if (appointment != null)
                    NextAppointmentCard(
                      appointment: appointment,
                      onTap: () => _openAppointment(appointment),
                    )
                  else
                    _placeholder(84),
                ],
                HomeSectionHeader(
                  title: 'تصفّح حسب الجهة',
                  actionText: 'كل الخدمات',
                  onAction: widget.onOpenServices,
                ),
                CategoryGrid(onTap: widget.onOpenServices),
                if (_popularLoading || _popular.isNotEmpty) ...[
                  const HomeSectionHeader(title: 'الخدمات الأكثر طلباً'),
                  if (_popularLoading)
                    _placeholder(150)
                  else
                    PopularServicesList(
                      services: _popular,
                      onTap: _openService,
                    ),
                ],
                if (_branchesLoading || _branches.isNotEmpty) ...[
                  HomeSectionHeader(
                    title: 'فروع قريبة منك',
                    actionText: 'عرض الخريطة',
                    onAction: () =>
                        Navigator.pushNamed(context, AppRoutes.branchDiscovery),
                  ),
                  if (_branchesLoading)
                    _placeholder(140)
                  else
                    NearbyBranchesList(
                      branches: _branches,
                      onTap: _openBranch,
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
