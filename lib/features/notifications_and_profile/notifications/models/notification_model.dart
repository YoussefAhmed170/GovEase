import 'package:cloud_firestore/cloud_firestore.dart';

enum NotificationType {
  queueNear,
  appointmentConfirmed,
  documentsReminder,
  serviceCompleted,
  ticketBooked,
  ticketCancelled,
  appointmentRescheduled,
  appointmentCancelled,
}

class NotificationModel {
  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final NotificationType type;
  final bool isRead;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.type,
    this.isRead = false,
  });

  factory NotificationModel.fromMap(String id, Map<String, dynamic> map) {
    return NotificationModel(
      id: id,
      title: map['title'] ?? '',
      body: map['body'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      type: _typeFromString(map['type']),
      isRead: map['isRead'] ?? false,
    );
  }

  static NotificationType _typeFromString(Object? value) {
    switch (value) {
      case 'ticket_booked':
        return NotificationType.ticketBooked;
      case 'ticket_cancelled':
        return NotificationType.ticketCancelled;
      case 'appointment_booked':
        return NotificationType.appointmentConfirmed;
      case 'appointment_rescheduled':
        return NotificationType.appointmentRescheduled;
      case 'appointment_cancelled':
        return NotificationType.appointmentCancelled;
      default:
        return NotificationType.queueNear;
    }
  }

  bool get isToday {
    final now = DateTime.now();
    return createdAt.year == now.year &&
        createdAt.month == now.month &&
        createdAt.day == now.day;
  }

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      title: title,
      body: body,
      createdAt: createdAt,
      type: type,
      isRead: isRead ?? this.isRead,
    );
  }
}
