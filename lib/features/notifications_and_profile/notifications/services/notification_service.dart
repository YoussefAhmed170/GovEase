import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/notification_model.dart';

class NotificationService {
  static const ticketBooked = 'ticket_booked';
  static const ticketCancelled = 'ticket_cancelled';
  static const appointmentBooked = 'appointment_booked';
  static const appointmentRescheduled = 'appointment_rescheduled';
  static const appointmentCancelled = 'appointment_cancelled';

  static const _months = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static String formatDate(DateTime date) =>
      '${date.day} ${_months[date.month - 1]}';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('notifications');

  Future<void> notify({
    required String type,
    required String title,
    required String body,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;
      await _collection.add({
        'userId': user.uid,
        'title': title,
        'body': body,
        'type': type,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  Future<List<NotificationModel>> getMyNotifications() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('يجب تسجيل الدخول أولاً');
    }
    final snapshot = await _collection
        .where('userId', isEqualTo: user.uid)
        .get();
    final items = snapshot.docs
        .map((doc) => NotificationModel.fromMap(doc.id, doc.data()))
        .toList();
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  Future<bool> hasUnread() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    final snapshot = await _collection
        .where('userId', isEqualTo: user.uid)
        .where('isRead', isEqualTo: false)
        .limit(1)
        .get();
    return snapshot.docs.isNotEmpty;
  }

  Future<void> markAsRead(String id) {
    return _collection.doc(id).update({'isRead': true});
  }

  Future<void> markAllAsRead(List<String> ids) async {
    if (ids.isEmpty) return;
    final batch = _firestore.batch();
    for (final id in ids) {
      batch.update(_collection.doc(id), {'isRead': true});
    }
    await batch.commit();
  }
}
