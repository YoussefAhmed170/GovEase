import '../models/notification_model.dart';

final List<NotificationModel> notificationsMockData = [
  NotificationModel(
    id: '1',
    title: 'أنت في الطابور الآن',
    body: 'تذكرتك A-047 في مركز خدمات وسط المدينة. أمامك 6 أشخاص.',
    createdAt: DateTime.now().subtract(const Duration(minutes: 8)),
    type: NotificationType.queueNear,
  ),
  NotificationModel(
    id: '2',
    title: 'تم تأكيد موعدك',
    body: 'إصدار جواز سفر — فرع حي النخيل، الخميس 29 أكتوبر الساعة 10:30 ص.',
    createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    type: NotificationType.appointmentConfirmed,
  ),
  NotificationModel(
    id: '3',
    title: 'تذكير بالمستندات',
    body: 'لا تنسَ إحضار صورتين شخصيتين وبطاقة شخصية سارية لموعد جواز السفر.',
    createdAt: DateTime.now().subtract(const Duration(days: 1)),
    type: NotificationType.documentsReminder,
    isRead: true,
  ),
  NotificationModel(
    id: '4',
    title: 'اكتملت خدمتك',
    body: 'تم تجديد رخصة القيادة بنجاح. التذكرة 112-L.',
    createdAt: DateTime(2026, 10, 12),
    type: NotificationType.serviceCompleted,
    isRead: true,
  ),
];
