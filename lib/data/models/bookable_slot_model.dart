class BookableSlotModel {
  final String id;
  final String time;
  final String label;
  final bool isAvailable;

  const BookableSlotModel({
    required this.id,
    required this.time,
    required this.label,
    this.isAvailable = true,
  });
}
