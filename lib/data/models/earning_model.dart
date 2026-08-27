enum EarningType { booking, tip, bonus, payout }

class EarningModel {
  final String id;
  final String title;
  final String description;
  final double amount;
  final EarningType type;
  final DateTime createdAt;

  const EarningModel({
    required this.id,
    required this.title,
    required this.description,
    required this.amount,
    required this.type,
    required this.createdAt,
  });
}

class DashboardStatsModel {
  final double todayEarnings;
  final double weekEarnings;
  final double monthEarnings;
  final int pendingBookings;
  final int todayBookings;
  final int activeStaff;
  final double avgRating;

  const DashboardStatsModel({
    required this.todayEarnings,
    required this.weekEarnings,
    required this.monthEarnings,
    required this.pendingBookings,
    required this.todayBookings,
    required this.activeStaff,
    required this.avgRating,
  });
}
