enum BookingType { ticket, appointment }

enum BookingStatus { waiting, confirmed, completed, cancelled }

class BookingModel {
  final String id;
  final String serviceName;
  final String branchName;
  final BookingType type;
  final BookingStatus status;
  final DateTime date;
  final String? timeSlot;
  final String? ticketNumber;
  final String? appointmentRef;
  final int? peopleAhead;
  final int? estimatedWaitMinutes;

  const BookingModel({
    required this.id,
    required this.serviceName,
    required this.branchName,
    required this.type,
    required this.status,
    required this.date,
    this.timeSlot,
    this.ticketNumber,
    this.appointmentRef,
    this.peopleAhead,
    this.estimatedWaitMinutes,
  });
}
