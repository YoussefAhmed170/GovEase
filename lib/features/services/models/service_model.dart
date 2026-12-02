class ServiceModel {
  String id;
  String name;
  String category;
  String description;
  String bookingMethod;
  String processingDuration;
  double fee;
  List<String> requiredDocuments;
  List<String> eligibilityConditions;
  List<String> steps;
  String iconPath;

  ServiceModel({
    this.id = '',
    required this.name,
    required this.category,
    required this.description,
    required this.bookingMethod,
    required this.processingDuration,
    required this.fee,
    required this.requiredDocuments,
    required this.eligibilityConditions,
    required this.steps,
    required this.iconPath,
  });

  factory ServiceModel.fromMap(Map<String, dynamic> data, {String id = ''}) {
    return ServiceModel(
      id: id,
      name: data['name'],
      category: data['category'],
      description: data['description'],
      bookingMethod: data['bookingMethod'],
      processingDuration: data['processingDuration'],
      fee: (data['fee'] as num).toDouble(),
      requiredDocuments: List<String>.from(data['requiredDocuments']),
      eligibilityConditions: List<String>.from(data['eligibilityConditions']),
      steps: List<String>.from(data['steps']),
      iconPath: data['iconPath'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'description': description,
      'bookingMethod': bookingMethod,
      'processingDuration': processingDuration,
      'fee': fee,
      'requiredDocuments': requiredDocuments,
      'eligibilityConditions': eligibilityConditions,
      'steps': steps,
      'iconPath': iconPath,
    };
  }
}
