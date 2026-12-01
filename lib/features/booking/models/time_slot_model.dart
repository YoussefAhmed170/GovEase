class TimeSlotModel {
  final String id;
  final String time;
  final int availableSeats;

  const TimeSlotModel({
    required this.id,
    required this.time,
    required this.availableSeats,
  });

  bool get isFull => availableSeats == 0;
  bool get isLastSeat => availableSeats == 1;
}
