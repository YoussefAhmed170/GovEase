import 'dart:math';

import '../data/booking_mock_data.dart';
import '../models/booking_model.dart';
import '../models/queue_info_model.dart';
import '../models/time_slot_model.dart';

class BookingService {
  Future<List<String>> getServices() async {
    return BookingsMockData.services;
  }

  Future<List<String>> getBranches() async {
    return BookingsMockData.branches;
  }

  Future<QueueInfoModel> getQueueInfo() async {
    return BookingsMockData.queueInfo;
  }

  DateTime get firstBookableDate => BookingsMockData.firstBookableDate;

  DateTime get lastBookableDate => BookingsMockData.lastBookableDate;

  String get appointmentNotice => BookingsMockData.appointmentNotice;

  String get ticketNotice => BookingsMockData.ticketNotice;

  bool isDayAvailable(DateTime date) {
    if (BookingsMockData.closedWeekdays.contains(date.weekday)) return false;
    final isFull = BookingsMockData.fullyBookedDates.any(
      (d) => d.year == date.year && d.month == date.month && d.day == date.day,
    );
    return !isFull;
  }

  Future<List<TimeSlotModel>> getTimeSlots(DateTime date) async {
    return BookingsMockData.timeSlots;
  }

  Future<BookingModel> createAppointment({
    required String serviceName,
    required String branchName,
    required DateTime date,
    required String timeSlot,
  }) async {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    final serial = Random().nextInt(1000).toString().padLeft(3, '0');

    return BookingModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      serviceName: serviceName,
      branchName: branchName,
      type: BookingType.appointment,
      status: BookingStatus.confirmed,
      date: date,
      timeSlot: timeSlot,
      appointmentRef: 'APT-$month$day-$serial',
    );
  }

  Future<BookingModel> createTicket({
    required String serviceName,
    required String branchName,
  }) async {
    final queue = BookingsMockData.queueInfo;
    final number = (queue.peopleWaiting + 1).toString().padLeft(3, '0');
    final now = DateTime.now();

    return BookingModel(
      id: now.millisecondsSinceEpoch.toString(),
      serviceName: serviceName,
      branchName: branchName,
      type: BookingType.ticket,
      status: BookingStatus.waiting,
      date: DateTime(now.year, now.month, now.day),
      ticketNumber: '${BookingsMockData.ticketPrefix}-$number',
      peopleAhead: queue.peopleWaiting,
      estimatedWaitMinutes: queue.estimatedWaitMinutes,
    );
  }
}
