import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';
import '../models/booking_model.dart';
import '../models/time_slot_model.dart';
import '../services/appointments_service.dart';
import '../services/booking_service.dart';
import '../services/tickets_service.dart';
import '../widgets/booking_dropdown_field.dart';
import '../widgets/booking_type_selector.dart';
import '../widgets/date_picker_section.dart';
import '../widgets/queue_info_card.dart';
import '../widgets/time_slote_card.dart';
import 'package:gov_ease/features/branches/data/branch_service.dart';
import 'package:gov_ease/features/branches/models/branch_model.dart';
import 'package:gov_ease/features/services/data/services_repository.dart';
import 'package:gov_ease/features/services/models/service_model.dart';
import 'appointment_confirmation_screen.dart';
import 'ticket_confirmation_screen.dart';

class BookingScreen extends StatefulWidget {
  final ServiceModel? service;
  final Branch? branch;

  const BookingScreen({
    super.key,
    this.service,
    this.branch,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final BookingService _bookingService = BookingService();
  final BranchService _branchService = BranchService();

  List<ServiceModel> _services = [];
  List<Branch> _branches = [];

  ServiceModel? _selectedService;
  Branch? _selectedBranch;
  BookingType _type = BookingType.ticket;
  bool _accepted = false;
  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _isLoadingBranches = false;
  String? _errorMessage;

  DateTime? _selectedDate;
  List<TimeSlotModel> _slots = [];
  String? _selectedSlotId;
  bool _isLoadingSlots = false;

  bool get _isTicket => _type == BookingType.ticket;

  static bool _allowsTicket(ServiceModel? service) {
    final method = service?.bookingMethod ?? '';
    return method.contains('تذكرة') || !method.contains('موعد');
  }

  static bool _allowsAppointment(ServiceModel? service) {
    final method = service?.bookingMethod ?? '';
    return method.contains('موعد') || !method.contains('تذكرة');
  }

  static BookingType _typeFor(ServiceModel service, BookingType current) {
    if (current == BookingType.ticket && !_allowsTicket(service)) {
      return BookingType.appointment;
    }
    if (current == BookingType.appointment && !_allowsAppointment(service)) {
      return BookingType.ticket;
    }
    return current;
  }

  void _onTypeChanged(BookingType type) {
    if (type == BookingType.ticket && !_allowsTicket(_selectedService)) {
      _showMessage('هذه الخدمة متاحة بالموعد فقط');
      return;
    }
    if (type == BookingType.appointment &&
        !_allowsAppointment(_selectedService)) {
      _showMessage('هذه الخدمة متاحة بالتذكرة فقط');
      return;
    }
    setState(() => _type = type);
  }

  void _showMessage(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), action: action));
  }

  bool get _canContinue {
    if (_isSubmitting) return false;
    if (_selectedService == null || _selectedBranch == null) return false;
    if (_isTicket) return _accepted;
    return _selectedDate != null && _selectedSlotId != null;
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final services = await _loadServiceOptions();

      if (services.isEmpty) {
        throw 'لا توجد خدمات متاحة حالياً';
      }

      final selectedService = widget.service ?? services.first;
      final branches = await _loadBranchOptions(selectedService);

      if (!mounted) return;
      setState(() {
        _services = services;
        _selectedService = selectedService;
        _type = _typeFor(selectedService, _type);
        _branches = branches;
        _selectedBranch = branches.isNotEmpty ? branches.first : null;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<List<ServiceModel>> _loadServiceOptions() async {
    final service = widget.service;
    if (service != null) return [service];

    final services = await ServicesRepository().getServices();
    final branch = widget.branch;
    if (branch == null) return services;

    return services
        .where((s) => branch.availableServiceIds.contains(s.id))
        .toList();
  }

  Future<List<Branch>> _loadBranchOptions(ServiceModel service) async {
    final branch = widget.branch;
    if (branch != null) return [branch];

    return _branchService.getBranchesForService(service.id);
  }

  Future<void> _onServiceChanged(String name) async {
    final service = _services.firstWhere((s) => s.name == name);
    if (service.id == _selectedService?.id) return;

    setState(() {
      _selectedService = service;
      _type = _typeFor(service, _type);
      if (widget.branch == null) {
        _branches = [];
        _selectedBranch = null;
        _isLoadingBranches = true;
      }
    });

    if (widget.branch != null) return;

    try {
      final branches = await _loadBranchOptions(service);

      if (!mounted || _selectedService?.id != service.id) return;
      setState(() {
        _branches = branches;
        _selectedBranch = branches.isNotEmpty ? branches.first : null;
        _isLoadingBranches = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoadingBranches = false;
      });
    }
  }

  void _onBranchChanged(String name) {
    setState(() {
      _selectedBranch = _branches.firstWhere((b) => b.name == name);
    });
  }

  Future<void> _onDateSelected(DateTime date) async {
    setState(() {
      _selectedDate = date;
      _selectedSlotId = null;
      _slots = [];
      _isLoadingSlots = true;
    });

    final slots = await _bookingService.getTimeSlots(date);

    if (!mounted) return;
    if (_selectedDate != date) return;
    setState(() {
      _slots = slots;
      _isLoadingSlots = false;
    });
  }

  Future<void> _onContinue() async {
    if (_isSubmitting) return;
    final service = _selectedService;
    final branch = _selectedBranch;
    if (service == null || branch == null) return;

    if (_isTicket) {
      await _submitTicket(service, branch);
    } else {
      await _submitAppointment(service, branch);
    }
  }

  Future<void> _submitTicket(ServiceModel service, Branch branch) async {
    setState(() => _isSubmitting = true);

    try {
      final ticket = await TicketsService().createTicket(
        service: service,
        branch: branch,
      );

      if (!mounted) return;
      setState(() => _isSubmitting = false);

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => TicketConfirmationScreen(
            ticket: ticket,
            noticeText: _bookingService.ticketNotice,
          ),
        ),
      );
    } on TicketBookingException catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showMessage(e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showMessage(
        'تعذر حجز التذكرة، حاول مرة أخرى',
        action: SnackBarAction(label: 'إعادة المحاولة', onPressed: _onContinue),
      );
    }
  }

  Future<void> _submitAppointment(ServiceModel service, Branch branch) async {
    final date = _selectedDate;
    if (date == null) return;

    final slot = _slots.firstWhere((s) => s.id == _selectedSlotId);

    setState(() => _isSubmitting = true);

    try {
      final appointment = await AppointmentsService().createAppointment(
        service: service,
        branch: branch,
        date: date,
        timeSlot: slot.time,
      );

      if (!mounted) return;
      setState(() => _isSubmitting = false);

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AppointmentConfirmationScreen(
            appointment: appointment,
            noticeText: _bookingService.appointmentNotice,
          ),
        ),
      );
    } on AppointmentBookingException catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showMessage(e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showMessage(
        'تعذر حجز الموعد، حاول مرة أخرى',
        action: SnackBarAction(label: 'إعادة المحاولة', onPressed: _onContinue),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _errorMessage != null
                    ? _buildError()
                    : Column(
                        children: [
                          Expanded(child: _buildContent()),
                          _buildBottomBar(),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context).maybePop(),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: SizedBox(
                width: 28,
                height: 28,
                child: CustomPaint(painter: _RightArrowPainter()),
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'حجز خدمة',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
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
            const Text(
              'حدث خطأ أثناء تحميل البيانات',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadData,
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      children: [
        const Text(
          'ما الذي تريد حجزه؟',
          style: TextStyle(color: AppColors.textHint),
        ),
        const SizedBox(height: 12),
        BookingDropdownField(
          label: 'الخدمة',
          icon: Icons.grid_view_rounded,
          value: _selectedService!.name,
          items: _services.map((s) => s.name).toList(),
          onChanged: _onServiceChanged,
        ),
        const SizedBox(height: 12),
        if (_isLoadingBranches)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_selectedBranch == null)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'لا توجد فروع تقدم هذه الخدمة حالياً',
              style: TextStyle(color: AppColors.textHint),
            ),
          )
        else
          BookingDropdownField(
            label: 'الفرع',
            icon: Icons.location_on_outlined,
            value: _selectedBranch!.name,
            items: _branches.map((b) => b.name).toList(),
            onChanged: _onBranchChanged,
          ),
        const SizedBox(height: 24),
        const Text(
          'طريقة الحجز',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 12),
        BookingTypeSelector(
          selected: _type,
          onChanged: _onTypeChanged,
        ),
        if (_isTicket && _selectedBranch != null) ...[
          const SizedBox(height: 20),
          QueueInfoCard(
            closingTime: _selectedBranch!.ticketCutoff,
            peopleWaiting: _selectedBranch!.waitingCount,
            estimatedWaitMinutes: _selectedBranch!.estimatedWaitMinutes,
          ),
          const SizedBox(height: 20),
          const Text(
            'شروط التذكرة',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '• التذكرة صالحة لليوم فقط، ولا تضمن خدمة فورية.',
            style: TextStyle(fontSize: 13, color: AppColors.textHint),
          ),
        ],
        if (!_isTicket) ...[
          const SizedBox(height: 20),
          DatePickerSection(
            firstDate: _bookingService.firstBookableDate,
            lastDate: _bookingService.lastBookableDate,
            selectedDate: _selectedDate,
            isDayAvailable: _bookingService.isDayAvailable,
            onDateSelected: _onDateSelected,
          ),
          if (_selectedDate != null) ...[
            const SizedBox(height: 20),
            const Text(
              'الأوقات المتاحة',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            _buildSlots(),
          ],
        ],
      ],
    );
  }

  Widget _buildSlots() {
    if (_isLoadingSlots) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        mainAxisExtent: 72,
      ),
      children: [
        for (final slot in _slots)
          TimeSlotCard(
            slot: slot,
            isSelected: _selectedSlotId == slot.id,
            onTap: () => setState(() => _selectedSlotId = slot.id),
          ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_isTicket)
            InkWell(
              onTap: () => setState(() => _accepted = !_accepted),
              child: Row(
                children: [
                  Checkbox(
                    value: _accepted,
                    activeColor: AppColors.actionBlue,
                    onChanged: (v) => setState(() => _accepted = v ?? false),
                  ),
                  const Expanded(
                    child: Text(
                      'قرأت الشروط وأوافق عليها، وسأتواجد قرب الفرع عند اقتراب دوري.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _canContinue ? _onContinue : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.actionBlue,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.actionBlue.withOpacity(0.35),
                disabledForegroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      _isTicket ? 'تأكيد حجز التذكرة' : 'تأكيد الموعد',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RightArrowPainter extends CustomPainter {
  const _RightArrowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.textPrimary
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(size.width * 0.38, size.height * 0.22)
      ..lineTo(size.width * 0.64, size.height * 0.5)
      ..lineTo(size.width * 0.38, size.height * 0.78);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
