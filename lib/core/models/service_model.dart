class ServiceModel {
  final String id;
  final String name;
  final String category;
  final String description;
  final String fee;
  final String duration;
  final List<String> bookingTypes;
  final List<String> requiredDocuments;
  final List<String> eligibility;
  final List<String> steps;

  ServiceModel({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.fee,
    required this.duration,
    required this.bookingTypes,
    required this.requiredDocuments,
    required this.eligibility,
    required this.steps,
  });

  // من Firestore إلى ServiceModel
  factory ServiceModel.fromMap(String id, Map<String, dynamic> map) {
    return ServiceModel(
      id: id,
      name: map['name'] ?? '',
      category: map['category'] ?? '',
      description: map['description'] ?? '',
      fee: map['fee'] ?? '',
      duration: map['duration'] ?? '',
      bookingTypes: List<String>.from(map['bookingTypes'] ?? []),
      requiredDocuments: List<String>.from(map['requiredDocuments'] ?? []),
      eligibility: List<String>.from(map['eligibility'] ?? []),
      steps: List<String>.from(map['steps'] ?? []),
    );
  }

  // من ServiceModel إلى Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'description': description,
      'fee': fee,
      'duration': duration,
      'bookingTypes': bookingTypes,
      'requiredDocuments': requiredDocuments,
      'eligibility': eligibility,
      'steps': steps,
    };
  }
}
