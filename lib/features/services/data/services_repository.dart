import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gov_ease/features/services/models/service_model.dart';
import 'package:gov_ease/features/services/data/sample_services.dart';

class ServicesRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Upload the existing mock services to Firestore
  Future<void> uploadSampleServices() async {
    final collection = _firestore.collection('services');

    for (int i = 0; i < services.length; i++) {
      await collection.doc('service_$i').set(services[i].toMap());
    }
  }

  Future<List<ServiceModel>> getServices() async {
    final snapshot = await _firestore.collection('services').get();

    return snapshot.docs.map((doc) {
      return ServiceModel.fromMap(doc.data(), id: doc.id);
    }).toList();
  }
}
