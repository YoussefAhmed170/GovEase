import 'package:gov_ease/core/models/ticket_model.dart';
import 'package:gov_ease/core/models/appointment_model.dart';

class BookingsMockData {
  // Tickets: one active, one completed
  static final List<TicketModel> tickets = [
    TicketModel(
      id: 'ticket_1',
      userId: 'mock_user',
      serviceId: 'service_0',
      serviceName: 'تجديد البطاقة الشخصية',
      branchId: 'branch_1',
      branchName: 'مركز خدمات وسط المدينة',
      referenceCode: 'A-047',
      status: 'waiting',
      peopleAhead: 6,
      estimatedWaitMinutes: 18,
      createdAt: DateTime(2026, 10, 26, 9, 12),
    ),
    TicketModel(
      id: 'ticket_2',
      userId: 'mock_user',
      serviceId: 'service_1',
      serviceName: 'تجديد رخصة القيادة',
      branchId: 'branch_2',
      branchName: 'مركز المرور - المنطقة الصناعية',
      referenceCode: 'L-112',
      status: 'completed',
      peopleAhead: 0,
      estimatedWaitMinutes: 0,
      createdAt: DateTime(2026, 10, 12, 8, 40),
    ),
  ];

  // Appointments: one upcoming, one cancelled
  static final List<AppointmentModel> appointments = [
    AppointmentModel(
      id: 'appt_1',
      userId: 'mock_user',
      serviceId: 'service_2',
      serviceName: 'إصدار جواز سفر',
      branchId: 'branch_3',
      branchName: 'فرع حي النخيل',
      referenceCode: 'APT-1029-083',
      status: 'confirmed',
      date: DateTime(2026, 10, 29),
      timeSlot: '10:30 ص',
    ),
    AppointmentModel(
      id: 'appt_2',
      userId: 'mock_user',
      serviceId: 'service_3',
      serviceName: 'شهادة براءة ذمة ضريبية',
      branchId: 'branch_4',
      branchName: 'فرع حي الروضة',
      referenceCode: 'APT-1005-021',
      status: 'cancelled',
      date: DateTime(2026, 10, 5),
      timeSlot: '11:00 ص',
    ),
  ];
  // Shown in the ticket tracking screen (will come from the branch later)
  static const String currentlyServing = 'A-041';
  static const String branchDistance = '1.2 كم';

  static const String branchAddress =
      'طريق النخيل الدائري، بجوار الحديقة العامة';

  static const List<String> appointmentDocuments = [
    'بطاقة شخصية سارية',
    'صورتان شخصيتان حديثتان',
    'جواز السفر السابق إن وُجد',
    'موافقة ولي الأمر لمن هم دون 18 سنة',
  ];
}
