
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gov_ease/features/branches/models/branch_model.dart';

class BranchService {
  final CollectionReference<Map<String, dynamic>> _branchesCollection =
      FirebaseFirestore.instance.collection('branches');

  Future<List<Branch>> getBranches() async {
    final snapshot = await _branchesCollection.get();

    final branches = snapshot.docs.map((doc) {
      return Branch.fromMap(doc.id, doc.data());
    }).toList();

    branches.sort(
      (a, b) => a.distanceKm.compareTo(b.distanceKm),
    );

    return branches;
  }

  Future<List<Branch>> getBranchesForService(String serviceId) async {
    final snapshot = await _branchesCollection
        .where('availableServiceIds', arrayContains: serviceId)
        .get();

    final branches = snapshot.docs.map((doc) {
      return Branch.fromMap(doc.id, doc.data());
    }).toList();

    branches.sort(
      (a, b) => a.distanceKm.compareTo(b.distanceKm),
    );

    return branches;
  }

  Future<Branch?> getBranch(String id) async {
    final doc = await _branchesCollection.doc(id).get();

    if (!doc.exists || doc.data() == null) {
      return null;
    }

    return Branch.fromMap(doc.id, doc.data()!);
  }
}
