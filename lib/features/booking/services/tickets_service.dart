import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gov_ease/features/booking/models/ticket_model.dart';
import 'package:gov_ease/features/branches/models/branch_model.dart';
import 'package:gov_ease/features/notifications_and_profile/notifications/services/notification_service.dart';
import 'package:gov_ease/features/services/models/service_model.dart';

class TicketBookingException implements Exception {
  final String message;

  const TicketBookingException(this.message);

  @override
  String toString() => message;
}

class TicketsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<TicketModel> createTicket({
    required ServiceModel service,
    required Branch branch,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const TicketBookingException('يجب تسجيل الدخول أولاً');
    }

    final branchRef = _firestore.collection('branches').doc(branch.id);
    final ticketRef = _firestore.collection('tickets').doc();

    final created = await _firestore.runTransaction<TicketModel>((
      transaction,
    ) async {
      final snapshot = await transaction.get(branchRef);
      final data = snapshot.data();

      if (!snapshot.exists || data == null) {
        throw const TicketBookingException('الفرع غير موجود');
      }

      final freshBranch = Branch.fromMap(snapshot.id, data);

      if (!freshBranch.isOpen) {
        throw const TicketBookingException(
          'الفرع مغلق حالياً، لا يمكن حجز تذكرة',
        );
      }

      if (freshBranch.isQueuePaused) {
        throw const TicketBookingException(
          'الطابور متوقف مؤقتاً في هذا الفرع',
        );
      }

      if (!freshBranch.availableServiceIds.contains(service.id)) {
        throw const TicketBookingException(
          'هذه الخدمة غير متاحة في هذا الفرع',
        );
      }

      final next = freshBranch.lastTicketNumber + 1;

      final ticket = TicketModel(
        id: ticketRef.id,
        userId: user.uid,
        serviceId: service.id,
        serviceName: service.name,
        branchId: freshBranch.id,
        branchName: freshBranch.name,
        referenceCode: 'A-${next.toString().padLeft(3, '0')}',
        status: 'waiting',
        peopleAhead: freshBranch.waitingCount,
        estimatedWaitMinutes: freshBranch.estimatedWaitMinutes,
        createdAt: DateTime.now(),
      );

      transaction.set(ticketRef, {
        ...ticket.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      transaction.update(branchRef, {
        'waitingCount': freshBranch.waitingCount + 1,
        'lastTicketNumber': next,
      });

      return ticket;
    });

    await NotificationService().notify(
      type: NotificationService.ticketBooked,
      title: 'تم حجز تذكرتك',
      body:
          'تذكرتك ${created.referenceCode} لخدمة ${created.serviceName} في ${created.branchName}.',
    );

    return created;
  }
}
