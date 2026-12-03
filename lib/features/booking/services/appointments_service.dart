import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gov_ease/features/booking/models/appointment_model.dart';
import 'package:gov_ease/features/branches/models/branch_model.dart';
import 'package:gov_ease/features/notifications_and_profile/notifications/services/notification_service.dart';
import 'package:gov_ease/features/services/models/service_model.dart';

class AppointmentBookingException implements Exception {
  final String message;

  const AppointmentBookingException(this.message);

  @override
  String toString() => message;
}

class AppointmentsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<AppointmentModel> createAppointment({
    required ServiceModel service,
    required Branch branch,
    required DateTime date,
    required String timeSlot,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AppointmentBookingException('يجب تسجيل الدخول أولاً');
    }

    final snapshot = await _firestore.collection('branches').doc(branch.id).get();
    final data = snapshot.data();

    if (!snapshot.exists || data == null) {
      throw const AppointmentBookingException('الفرع غير موجود');
    }

    final freshBranch = Branch.fromMap(snapshot.id, data);

    if (!freshBranch.isOpen) {
      throw const AppointmentBookingException(
        'الفرع مغلق حالياً، لا يمكن حجز موعد',
      );
    }

    if (!freshBranch.availableServiceIds.contains(service.id)) {
      throw const AppointmentBookingException(
        'هذه الخدمة غير متاحة في هذا الفرع',
      );
    }

    final day = DateTime(date.year, date.month, date.day);
    final month = day.month.toString().padLeft(2, '0');
    final dayOfMonth = day.day.toString().padLeft(2, '0');
    final serial = Random().nextInt(1000).toString().padLeft(3, '0');

    final appointmentRef = _firestore.collection('appointments').doc();

    final appointment = AppointmentModel(
      id: appointmentRef.id,
      userId: user.uid,
      serviceId: service.id,
      serviceName: service.name,
      branchId: freshBranch.id,
      branchName: freshBranch.name,
      referenceCode: 'APT-$month$dayOfMonth-$serial',
      status: 'confirmed',
      date: day,
      timeSlot: timeSlot,
    );

    await appointmentRef.set({
      ...appointment.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    await NotificationService().notify(
      type: NotificationService.appointmentBooked,
      title: 'تم تأكيد موعدك',
      body:
          'موعدك ${appointment.referenceCode} لخدمة ${appointment.serviceName} في ${appointment.branchName} يوم ${NotificationService.formatDate(day)} الساعة $timeSlot.',
    );

    return appointment;
  }
}
