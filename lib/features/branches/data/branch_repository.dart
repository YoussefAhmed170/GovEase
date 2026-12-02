
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gov_ease/features/branches/models/branch_model.dart';

class BranchRepository {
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
}
