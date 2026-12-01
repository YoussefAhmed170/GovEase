import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';

import '../models/time_slot_model.dart';
import '../services/booking_service.dart';

class AppointmentScreen extends StatefulWidget {
  final String serviceName;
  final String branchName;

  const AppointmentScreen({
    super.key,
    required this.serviceName,
    required this.branchName,
  });

  @override
  State<AppointmentScreen> createState() => _AppointmentScreenState();
}

class _AppointmentScreenState extends State<AppointmentScreen> {
  final BookingService _bookingService = BookingService();

  DateTime? _selectedDate;
  TimeSlotModel? _selectedSlot;
  List<TimeSlotModel> _slots = [];
  bool _loadingSlots = false;

  @override
  void initState() {
    super.initState();
    _selectedDate = _bookingService.firstBookableDate;
    _loadSlots(_selectedDate!);
  }

  Future<void> _loadSlots(DateTime date) async {
    setState(() {
      _loadingSlots = true;
      _selectedSlot = null;
    });

    final slots = await _bookingService.getTimeSlots(date);

    if (!mounted) return;

    setState(() {
      _slots = slots;
      _loadingSlots = false;
    });
  }

  bool _isDayAvailable(DateTime date) {
    return _bookingService.isDayAvailable(date);
  }

  void _confirmAppointment() {
    if (_selectedDate == null || _selectedSlot == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم اختيار ${_selectedSlot!.time} بنجاح (تجريبي)'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          iconTheme: const IconThemeData(color: AppColors.textPrimary),
          title: const Text(
            'حجز خدمة',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 18),
          ),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            children: [
              _buildBookingInfo(),
              const SizedBox(height: 20),
              _buildCalendar(),
              const SizedBox(height: 24),
              _buildSlotsTitle(),
              const SizedBox(height: 12),
              _buildSlots(),
            ],
          ),
        ),
        bottomNavigationBar: _buildBottomBar(),
      ),
    );
  }

  Widget _buildBookingInfo() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.serviceName,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.branchName,
            style: const TextStyle(color: AppColors.textHint),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: CalendarDatePicker(
        initialDate: _selectedDate!,
        firstDate: _bookingService.firstBookableDate,
        lastDate: _bookingService.lastBookableDate,
        selectableDayPredicate: _isDayAvailable,
        onDateChanged: (date) {
          setState(() {
            _selectedDate = date;
          });
          _loadSlots(date);
        },
        currentDate: DateTime.now(),
      ),
    );
  }

  Widget _buildSlotsTitle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: const [
        Text(
          'الأوقات المتاحة',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildSlots() {
    if (_loadingSlots) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_slots.isEmpty) {
      return const Center(child: Text('لا توجد مواعيد متاحة'));
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _slots.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.15,
      ),
      itemBuilder: (context, index) {
        final slot = _slots[index];
        final isSelected = _selectedSlot?.id == slot.id;
        final isFull = slot.isFull;

        return GestureDetector(
          onTap: isFull
              ? null
              : () {
                  setState(() {
                    _selectedSlot = slot;
                  });
                },
          child: Container(
            decoration: BoxDecoration(
              color: isFull
                  ? AppColors.background
                  : isSelected
                  ? AppColors.actionBlue
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? AppColors.actionBlue : AppColors.border,
              ),
            ),
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  slot.time,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: isFull
                        ? AppColors.textHint
                        : isSelected
                        ? Colors.white
                        : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  isFull
                      ? 'ممتلئ'
                      : slot.isLastSeat
                      ? 'آخر مقعد'
                      : '${slot.availableSeats} أماكن',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    color: isFull
                        ? AppColors.textHint
                        : isSelected
                        ? Colors.white
                        : AppColors.textHint,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SizedBox(
        height: 52,
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _selectedSlot == null ? null : _confirmAppointment,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.actionBlue,
            disabledBackgroundColor: AppColors.actionBlue.withOpacity(0.35),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: const Text(
            'تأكيد الموعد',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
