import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gov_ease/features/booking/models/appointment_model.dart';
import 'package:gov_ease/features/booking/models/ticket_model.dart';
import 'package:gov_ease/features/branches/data/branch_service.dart';
import 'package:gov_ease/features/branches/models/branch_model.dart';
import 'package:gov_ease/features/notifications_and_profile/notifications/services/notification_service.dart';

class MyBookingsException implements Exception {
  final String message;

  const MyBookingsException(this.message);

  @override
  String toString() => message;
}

class MyBookingsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final BranchService _branchService = BranchService();

  String _requireUid() {
    final user = _auth.currentUser;
    if (user == null) {
      throw const MyBookingsException('يجب تسجيل الدخول أولاً');
    }
    return user.uid;
  }

  Future<List<TicketModel>> getMyTickets() async {
    final uid = _requireUid();
    final snapshot = await _firestore
        .collection('tickets')
        .where('userId', isEqualTo: uid)
        .get();

    final tickets = snapshot.docs
        .map((doc) => TicketModel.fromMap(doc.id, doc.data()))
        .toList();

    tickets.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return tickets;
  }

  Future<List<AppointmentModel>> getMyAppointments() async {
    final uid = _requireUid();
    final snapshot = await _firestore
        .collection('appointments')
        .where('userId', isEqualTo: uid)
        .get();

    final appointments = snapshot.docs
        .map((doc) => AppointmentModel.fromMap(doc.id, doc.data()))
        .toList();

    appointments.sort((a, b) => a.date.compareTo(b.date));
    return appointments;
  }

  Future<TicketModel?> getTicket(String id) async {
    final doc = await _firestore.collection('tickets').doc(id).get();
    final data = doc.data();
    if (!doc.exists || data == null) return null;
    return TicketModel.fromMap(doc.id, data);
  }

  Future<Branch?> getBranch(String branchId) {
    return _branchService.getBranch(branchId);
  }

  Future<List<String>> getRequiredDocuments(String serviceId) async {
    final doc = await _firestore.collection('services').doc(serviceId).get();
    final data = doc.data();
    if (!doc.exists || data == null) return [];
    return List<String>.from(data['requiredDocuments'] ?? []);
  }

  Future<void> cancelTicket(String ticketId) async {
    final uid = _requireUid();
    final ticketRef = _firestore.collection('tickets').doc(ticketId);
    Map<String, dynamic> cancelled = {};

    await _firestore.runTransaction<void>((transaction) async {
      final ticketSnapshot = await transaction.get(ticketRef);
      final ticketData = ticketSnapshot.data();
      cancelled = ticketData ?? {};

      if (!ticketSnapshot.exists || ticketData == null) {
        throw const MyBookingsException('التذكرة غير موجودة');
      }

      if (ticketData['userId'] != uid) {
        throw const MyBookingsException('لا يمكنك إلغاء هذه التذكرة');
      }

      final status = ticketData['status'];
      if (status == 'called' || status == 'inService') {
        throw const MyBookingsException(
          'لا يمكن إلغاء التذكرة بعد النداء عليها',
        );
      }
      if (status != 'waiting') {
        throw const MyBookingsException('هذه التذكرة غير قابلة للإلغاء');
      }

      final branchId = (ticketData['branchId'] ?? '') as String;
      final branchRef = branchId.isEmpty
          ? null
          : _firestore.collection('branches').doc(branchId);
      final branchSnapshot =
          branchRef == null ? null : await transaction.get(branchRef);
      final branchData = branchSnapshot?.data();

      transaction.update(ticketRef, {'status': 'cancelled'});

      if (branchRef != null && branchSnapshot!.exists && branchData != null) {
        final waitingCount =
            (branchData['waitingCount'] as num?)?.toInt() ?? 0;
        transaction.update(branchRef, {
          'waitingCount': waitingCount > 0 ? waitingCount - 1 : 0,
        });
      }
    });

    await NotificationService().notify(
      type: NotificationService.ticketCancelled,
      title: 'تم إلغاء تذكرتك',
      body:
          'تم إلغاء التذكرة ${cancelled['referenceCode'] ?? ''} لخدمة ${cancelled['serviceName'] ?? ''}.',
    );
  }

  Future<void> cancelAppointment(String appointmentId) async {
    final uid = _requireUid();
    final appointmentRef =
        _firestore.collection('appointments').doc(appointmentId);

    final snapshot = await appointmentRef.get();
    final data = snapshot.data();

    if (!snapshot.exists || data == null) {
      throw const MyBookingsException('الموعد غير موجود');
    }

    if (data['userId'] != uid) {
      throw const MyBookingsException('لا يمكنك إلغاء هذا الموعد');
    }

    if (data['status'] != 'confirmed') {
      throw const MyBookingsException('هذا الموعد غير قابل للإلغاء');
    }

    await appointmentRef.update({'status': 'cancelled'});

    await NotificationService().notify(
      type: NotificationService.appointmentCancelled,
      title: 'تم إلغاء موعدك',
      body:
          'تم إلغاء الموعد ${data['referenceCode'] ?? ''} لخدمة ${data['serviceName'] ?? ''}.',
    );
  }

  Future<void> rescheduleAppointment({
    required String appointmentId,
    required DateTime newDate,
    required String newTimeSlot,
  }) async {
    final uid = _requireUid();
    final appointmentRef =
        _firestore.collection('appointments').doc(appointmentId);

    final snapshot = await appointmentRef.get();
    final data = snapshot.data();

    if (!snapshot.exists || data == null) {
      throw const MyBookingsException('الموعد غير موجود');
    }

    if (data['userId'] != uid) {
      throw const MyBookingsException('لا يمكنك تعديل هذا الموعد');
    }

    if (data['status'] != 'confirmed') {
      throw const MyBookingsException('هذا الموعد غير قابل لإعادة الجدولة');
    }

    final day = DateTime(newDate.year, newDate.month, newDate.day);
    final currentDate = (data['date'] as Timestamp?)?.toDate();
    final sameDay = currentDate != null &&
        currentDate.year == day.year &&
        currentDate.month == day.month &&
        currentDate.day == day.day;

    if (sameDay && data['timeSlot'] == newTimeSlot) {
      throw const MyBookingsException('اختر موعداً مختلفاً عن الموعد الحالي');
    }

    await appointmentRef.update({
      'date': Timestamp.fromDate(day),
      'timeSlot': newTimeSlot,
    });

    await NotificationService().notify(
      type: NotificationService.appointmentRescheduled,
      title: 'تم تعديل موعدك',
      body:
          'موعدك ${data['referenceCode'] ?? ''} لخدمة ${data['serviceName'] ?? ''} أصبح يوم ${NotificationService.formatDate(day)} الساعة $newTimeSlot.',
    );
  }
}
