class PartnerServiceModel {
  final String id;
  final String name;
  final String category;
  final double price;
  final int durationMinutes;
  final bool isActive;
  final int bookingsCount;

  const PartnerServiceModel({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.durationMinutes,
    this.isActive = true,
    this.bookingsCount = 0,
  });

  PartnerServiceModel copyWith({bool? isActive, double? price}) {
    return PartnerServiceModel(
      id: id,
      name: name,
      category: category,
      price: price ?? this.price,
      durationMinutes: durationMinutes,
      isActive: isActive ?? this.isActive,
      bookingsCount: bookingsCount,
    );
  }
}
