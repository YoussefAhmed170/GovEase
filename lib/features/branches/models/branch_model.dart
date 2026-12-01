enum QueueStatus {
  normal, // أخضر
  busy, // أصفر
  paused, // رمادي (الطابور متوقف)
}

class Branch {
  final String id;
  final String name;
  final String region;
  final double distanceKm;
  final String address;

  // ساعات العمل
  final String workingDays;
  final String workingHours;
  final String closedDays;
  final String ticketCutoff;

  // الحالة الحالية
  final bool isOpen;
  final bool isQueuePaused;
  final int waitingCount;
  final int estimatedWaitMinutes;

  final List<String> facilities;
  final List<String> services;

  /// مكان الدبوس على الخريطة الثابتة (قيمة بين 0 و 1)
  final double mapX;
  final double mapY;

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
    required this.services,
    required this.mapX,
    required this.mapY,
  });

  int get servicesCount => services.length;


  static const int busyThreshold = 20;

  QueueStatus get queueStatus {
    if (isQueuePaused) return QueueStatus.paused;
    if (waitingCount >= busyThreshold) return QueueStatus.busy;
    return QueueStatus.normal;
  }
}
