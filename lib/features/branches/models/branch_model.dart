
enum QueueStatus {
  normal,
  busy,
  paused,
}

class Branch {
  final String id;
  final String name;
  final String region;
  final double distanceKm;
  final String address;

  final String workingDays;
  final String workingHours;
  final String closedDays;
  final String ticketCutoff;

  final bool isOpen;
  final bool isQueuePaused;
  final int waitingCount;
  final int estimatedWaitMinutes;

  final List<String> facilities;

  final List<String> availableServiceIds;

  final List<String> services;

  final double mapX;
  final double mapY;

  final int lastTicketNumber;
  final String currentlyServingTicket;

  const Branch({
    required this.id,
    required this.name,
    required this.region,
    required this.distanceKm,
    required this.address,
    required this.workingDays,
    required this.workingHours,
    required this.closedDays,
    required this.ticketCutoff,
    required this.isOpen,
    required this.isQueuePaused,
    required this.waitingCount,
    required this.estimatedWaitMinutes,
    required this.facilities,
    required this.availableServiceIds,
    required this.services,
    required this.mapX,
    required this.mapY,
    this.lastTicketNumber = 0,
    this.currentlyServingTicket = '',
  });

  factory Branch.fromMap(String id, Map<String, dynamic> map) {
    return Branch(
      id: id,
      name: map['name'] ?? '',
      region: map['region'] ?? '',
      distanceKm: (map['distanceKm'] as num?)?.toDouble() ?? 0.0,
      address: map['address'] ?? '',
      workingDays: map['workingDays'] ?? '',
      workingHours: map['workingHours'] ?? '',
      closedDays: map['closedDays'] ?? '',
      ticketCutoff: map['ticketCutoff'] ?? '',
      isOpen: map['isOpen'] ?? false,
      isQueuePaused: map['isQueuePaused'] ?? false,
      waitingCount: (map['waitingCount'] as num?)?.toInt() ?? 0,
      estimatedWaitMinutes:
          (map['estimatedWaitMinutes'] as num?)?.toInt() ?? 0,
      facilities: List<String>.from(map['facilities'] ?? []),
      availableServiceIds:
          List<String>.from(map['availableServiceIds'] ?? []),
      services: List<String>.from(map['services'] ?? []),
      mapX: (map['mapX'] as num?)?.toDouble() ?? 0.0,
      mapY: (map['mapY'] as num?)?.toDouble() ?? 0.0,
      lastTicketNumber: (map['lastTicketNumber'] as num?)?.toInt() ?? 0,
      currentlyServingTicket: map['currentlyServingTicket'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'region': region,
      'distanceKm': distanceKm,
      'address': address,
      'workingDays': workingDays,
      'workingHours': workingHours,
      'closedDays': closedDays,
      'ticketCutoff': ticketCutoff,
      'isOpen': isOpen,
      'isQueuePaused': isQueuePaused,
      'waitingCount': waitingCount,
      'estimatedWaitMinutes': estimatedWaitMinutes,
      'facilities': facilities,
      'availableServiceIds': availableServiceIds,
      'services': services,
      'mapX': mapX,
      'mapY': mapY,
      'lastTicketNumber': lastTicketNumber,
      'currentlyServingTicket': currentlyServingTicket,
    };
  }

  int get servicesCount => availableServiceIds.length;

  static const int busyThreshold = 20;

  QueueStatus get queueStatus {
    if (isQueuePaused) {
      return QueueStatus.paused;
    }

    if (waitingCount >= busyThreshold) {
      return QueueStatus.busy;
    }

    return QueueStatus.normal;
  }
}
