import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final DateTime createdAt;
  final bool notifyTurnApproaching;
  final bool notifyTicketStatus;
  final bool notifyAppointmentReminder;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.createdAt,
    this.notifyTurnApproaching = true,
    this.notifyTicketStatus = true,
    this.notifyAppointmentReminder = true,
  });

  factory UserModel.fromMap(String uid, Map<String, dynamic> map) {
    return UserModel(
      uid: uid,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      notifyTurnApproaching: map['notifyTurnApproaching'] ?? true,
      notifyTicketStatus: map['notifyTicketStatus'] ?? true,
      notifyAppointmentReminder: map['notifyAppointmentReminder'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'createdAt': Timestamp.fromDate(createdAt),
      'notifyTurnApproaching': notifyTurnApproaching,
      'notifyTicketStatus': notifyTicketStatus,
      'notifyAppointmentReminder': notifyAppointmentReminder,
    };
  }
}
