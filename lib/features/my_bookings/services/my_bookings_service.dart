import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gov_ease/features/booking/models/appointment_model.dart';
import 'package:gov_ease/features/booking/models/ticket_model.dart';
import 'package:gov_ease/features/branches/data/branch_service.dart';
import 'package:gov_ease/features/branches/models/branch_model.dart';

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
}
