enum StaffStatus { active, inactive, onLeave }

class StaffModel {
  final String id;
  final String name;
  final String phone;
  final String role;
  final List<String> skills;
  final StaffStatus status;
  final double rating;
  final int completedJobs;

  const StaffModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    this.skills = const [],
    this.status = StaffStatus.active,
    this.rating = 0,
    this.completedJobs = 0,
  });
}
