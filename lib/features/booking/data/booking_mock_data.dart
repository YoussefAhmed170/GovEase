import '../models/queue_info_model.dart';
import '../models/time_slot_model.dart';

class BookingsMockData {
  static const List<String> services = [
    'استخراج شهادة ميلاد وقيد عائلي',
    'استخراج أو تجديد البطاقة',
    'خدمات المرور ورخص القيادة والسيارات',
    'خدمات السجل المدني والأحوال المدنية',
    'الشهر العقاري والتوثيق',
    'الضرائب والتأمينات',
    'خدمات المحليات',
    'الكهرباء والمياه والغاز',
    'خدمات الجامعات والمحافظات',
  ];

  static const List<String> branches = [
    'مركز خدمات وسط المدينة',
    'فرع حي النخيل',
  ];

  static const QueueInfoModel queueInfo = QueueInfoModel(
    isOpen: true,
    closingTime: '2:30 م',
    peopleWaiting: 14,
    estimatedWaitMinutes: 25,
  );

  static const String ticketPrefix = 'A';

  static const String ticketNotice =
      'سنبلغك عندما يبقى 3 أشخاص أمامك. احرص على أن تكون في الفرع قبل دورك بـ 10 دقائق تقريباً. لا يضمن الحجز خدمة فورية.';

  static const String appointmentNotice =
      'احضر قبل موعدك بـ 10 دقائق، ومعك 4 مستندات مطلوبة. سنرسل لك تذكيراً قبل يوم من الموعد.';

  static DateTime get firstBookableDate {
    final t = DateTime.now();
    return DateTime(t.year, t.month, t.day + 1);
  }

  static DateTime get lastBookableDate {
    final t = DateTime.now();
    return DateTime(t.year + 1, t.month, t.day);
  }

  static const List<int> closedWeekdays = [DateTime.friday];

  static List<DateTime> get fullyBookedDates {
    final t = DateTime.now();
    return [
      3,
      10,
      17,
    ].map((d) => DateTime(t.year, t.month, t.day + d)).toList();
  }

  static const List<TimeSlotModel> timeSlots = [
    TimeSlotModel(id: 's1', time: '8:00 ص', availableSeats: 0),
    TimeSlotModel(id: 's2', time: '8:30 ص', availableSeats: 1),
    TimeSlotModel(id: 's3', time: '9:00 ص', availableSeats: 2),
    TimeSlotModel(id: 's4', time: '9:30 ص', availableSeats: 3),
    TimeSlotModel(id: 's5', time: '10:00 ص', availableSeats: 4),
    TimeSlotModel(id: 's6', time: '10:30 ص', availableSeats: 4),
    TimeSlotModel(id: 's7', time: '11:00 ص', availableSeats: 0),
    TimeSlotModel(id: 's8', time: '11:30 ص', availableSeats: 1),
    TimeSlotModel(id: 's9', time: '12:00 م', availableSeats: 2),
    TimeSlotModel(id: 's10', time: '12:30 م', availableSeats: 3),
    TimeSlotModel(id: 's11', time: '1:00 م', availableSeats: 4),
    TimeSlotModel(id: 's12', time: '1:30 م', availableSeats: 4),
  ];
}
