enum KycStatus { pending, submitted, verified, rejected }

class PartnerModel {
  final String id;
  final String businessName;
  final String ownerName;
  final String phone;
  final String email;
  final String category;
  final String city;
  final KycStatus kycStatus;
  final double rating;
  final int totalBookings;

  const PartnerModel({
    required this.id,
    required this.businessName,
    required this.ownerName,
    required this.phone,
    required this.email,
    required this.category,
    required this.city,
    this.kycStatus = KycStatus.pending,
    this.rating = 0,
    this.totalBookings = 0,
  });

  PartnerModel copyWith({
    String? businessName,
    String? ownerName,
    String? email,
    String? category,
    String? city,
    KycStatus? kycStatus,
  }) {
    return PartnerModel(
      id: id,
      businessName: businessName ?? this.businessName,
      ownerName: ownerName ?? this.ownerName,
      phone: phone,
      email: email ?? this.email,
      category: category ?? this.category,
      city: city ?? this.city,
      kycStatus: kycStatus ?? this.kycStatus,
      rating: rating,
      totalBookings: totalBookings,
    );
  }
}
