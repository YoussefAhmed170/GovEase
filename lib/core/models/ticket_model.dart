import 'package:cloud_firestore/cloud_firestore.dart';

class TicketModel {
  final String id;
  final String userId;
  final String serviceId;
  final String serviceName;
  final String branchId;
  final String branchName;
  final String referenceCode;
  final String status;
  final int peopleAhead;
  final int estimatedWaitMinutes;
  final DateTime createdAt;

  TicketModel({
    required this.id,
    required this.userId,
    required this.serviceId,
    required this.serviceName,
    required this.branchId,
    required this.branchName,
    required this.referenceCode,
    required this.status,
    required this.peopleAhead,
    required this.estimatedWaitMinutes,
    required this.createdAt,
  });

  factory TicketModel.fromMap(String id, Map<String, dynamic> map) {
    return TicketModel(
      id: id,
      userId: map['userId'] ?? '',
      serviceId: map['serviceId'] ?? '',
      serviceName: map['serviceName'] ?? '',
      branchId: map['branchId'] ?? '',
      branchName: map['branchName'] ?? '',
      referenceCode: map['referenceCode'] ?? '',
      status: map['status'] ?? 'waiting',
      peopleAhead: map['peopleAhead'] ?? 0,
      estimatedWaitMinutes: map['estimatedWaitMinutes'] ?? 0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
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
      'peopleAhead': peopleAhead,
      'estimatedWaitMinutes': estimatedWaitMinutes,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
