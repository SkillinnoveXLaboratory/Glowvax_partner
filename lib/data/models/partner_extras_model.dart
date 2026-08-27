class AvailabilitySlotModel {
  final String day;
  final String startTime;
  final String endTime;
  final bool isAvailable;

  const AvailabilitySlotModel({
    required this.day,
    required this.startTime,
    required this.endTime,
    this.isAvailable = true,
  });

  Map<String, dynamic> toJson() => {
        'day': day,
        'startTime': startTime,
        'endTime': endTime,
        'isOff': !isAvailable,
      };
}

class LeaveModel {
  final String id;
  final DateTime date;
  final String reason;
  final String status;

  const LeaveModel({
    required this.id,
    required this.date,
    required this.reason,
    required this.status,
  });
}

class PartnerStatsModel {
  final int totalBookings;
  final int completedBookings;
  final double totalRevenue;
  final double rating;

  const PartnerStatsModel({
    required this.totalBookings,
    required this.completedBookings,
    required this.totalRevenue,
    required this.rating,
  });
}
