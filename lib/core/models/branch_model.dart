class BranchModel {
  final String id;
  final String name;
  final String area;
  final String address;
  final String phone;
  final double latitude;
  final double longitude;
  final bool isQueueActive;
  final int waitingCount;
  final int estimatedWaitMinutes;
  final String currentlyServingTicket;
  final int lastTicketNumber;
  final String workingHours;
  final List<String> facilities;
  final List<String> availableServiceIds;

  BranchModel({
    required this.id,
    required this.name,
    required this.area,
    required this.address,
    required this.phone,
    required this.latitude,
    required this.longitude,
    required this.isQueueActive,
    required this.waitingCount,
    required this.estimatedWaitMinutes,
    required this.currentlyServingTicket,
    required this.lastTicketNumber,
    required this.workingHours,
    required this.facilities,
    required this.availableServiceIds,
  });

  factory BranchModel.fromMap(String id, Map<String, dynamic> map) {
    return BranchModel(
      id: id,
      name: map['name'] ?? '',
      area: map['area'] ?? '',
      address: map['address'] ?? '',
      phone: map['phone'] ?? '',
      latitude: (map['latitude'] ?? 0).toDouble(),
      longitude: (map['longitude'] ?? 0).toDouble(),
      isQueueActive: map['isQueueActive'] ?? true,
      waitingCount: map['waitingCount'] ?? 0,
      estimatedWaitMinutes: map['estimatedWaitMinutes'] ?? 0,
      currentlyServingTicket: map['currentlyServingTicket'] ?? '',
      lastTicketNumber: map['lastTicketNumber'] ?? 0,
      workingHours: map['workingHours'] ?? '',
      facilities: List<String>.from(map['facilities'] ?? []),
      availableServiceIds: List<String>.from(map['availableServiceIds'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'area': area,
      'address': address,
      'phone': phone,
      'latitude': latitude,
      'longitude': longitude,
      'isQueueActive': isQueueActive,
      'waitingCount': waitingCount,
      'estimatedWaitMinutes': estimatedWaitMinutes,
      'currentlyServingTicket': currentlyServingTicket,
      'lastTicketNumber': lastTicketNumber,
      'workingHours': workingHours,
      'facilities': facilities,
      'availableServiceIds': availableServiceIds,
    };
  }
}
