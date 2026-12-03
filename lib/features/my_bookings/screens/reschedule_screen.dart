import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';
import 'package:gov_ease/features/booking/models/appointment_model.dart';
import 'package:gov_ease/features/booking/models/time_slot_model.dart';
import 'package:gov_ease/features/booking/services/booking_service.dart';
import 'package:gov_ease/features/booking/widgets/date_picker_section.dart';
import 'package:gov_ease/features/booking/widgets/time_slote_card.dart';
import 'package:gov_ease/main_layout_screen.dart';
import '../services/my_bookings_service.dart';
import '../widgets/appointment_info_card.dart';

class RescheduleScreen extends StatefulWidget {
  final AppointmentModel appointment;

  const RescheduleScreen({super.key, required this.appointment});

  @override
  State<RescheduleScreen> createState() => _RescheduleScreenState();
}

class _RescheduleScreenState extends State<RescheduleScreen> {
  final BookingService _bookingService = BookingService();
  final MyBookingsService _service = MyBookingsService();

  DateTime? _selectedDate;
  List<TimeSlotModel> _slots = [];
  String? _selectedSlotId;
  bool _isLoadingSlots = false;
  bool _isSaving = false;

  bool get _canConfirm =>
      !_isSaving && _selectedDate != null && _selectedSlotId != null;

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

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _onConfirm() async {
    if (_isSaving) return;
    final date = _selectedDate;
    if (date == null) return;
    final slot = _slots.firstWhere((s) => s.id == _selectedSlotId);

    setState(() => _isSaving = true);

    try {
      await _service.rescheduleAppointment(
        appointmentId: widget.appointment.id,
        newDate: date,
        newTimeSlot: slot.time,
      );
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const MainLayoutScreen(initialIndex: 1),
        ),
        (route) => false,
      );
    } on MyBookingsException catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showMessage(e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showMessage('تعذر تغيير الموعد، حاول مرة أخرى');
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
            'تغيير الموعد',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Text(
                    'الموعد الحالي',
                    style: TextStyle(color: AppColors.textHint),
                  ),
                  const SizedBox(height: 12),
                  AppointmentInfoCard(appointment: widget.appointment),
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
              ),
            ),
            _buildBottomBar(),
          ],
        ),
      ),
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
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: _canConfirm ? _onConfirm : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.actionBlue,
              foregroundColor: Colors.white,
              disabledBackgroundColor: AppColors.actionBlue.withValues(
                alpha: 0.35,
              ),
              disabledForegroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: _isSaving
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    'تأكيد التغيير',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
          ),
        ),
      ),
    );
  }
}
