class QueueInfoModel {
  final bool isOpen;
  final String closingTime;
  final int peopleWaiting;
  final int estimatedWaitMinutes;

  const QueueInfoModel({
    required this.isOpen,
    required this.closingTime,
    required this.peopleWaiting,
    required this.estimatedWaitMinutes,
  });
}
