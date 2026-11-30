import 'package:cloud_firestore/cloud_firestore.dart';

class AppointmentModel {
  final String id;
  final String userId;
  final String serviceId;
  final String serviceName;
  final String branchId;
  final String branchName;
  final String referenceCode;
  final String status;
  final DateTime date;
  final String timeSlot;

  AppointmentModel({
    required this.id,
    required this.userId,
    required this.serviceId,
    required this.serviceName,
    required this.branchId,
    required this.branchName,
    required this.referenceCode,
    required this.status,
    required this.date,
    required this.timeSlot,
  });

  factory AppointmentModel.fromMap(String id, Map<String, dynamic> map) {
    return AppointmentModel(
      id: id,
      userId: map['userId'] ?? '',
      serviceId: map['serviceId'] ?? '',
      serviceName: map['serviceName'] ?? '',
      branchId: map['branchId'] ?? '',
      branchName: map['branchName'] ?? '',
      referenceCode: map['referenceCode'] ?? '',
      status: map['status'] ?? 'confirmed',
      date: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      timeSlot: map['timeSlot'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'serviceId': serviceId,
      'serviceName': serviceName,
      'branchId': branchId,
      'branchName': branchName,
      'referenceCode': referenceCode,
      'status': status,
      'date': Timestamp.fromDate(date),
      'timeSlot': timeSlot,
    };
  }
}
