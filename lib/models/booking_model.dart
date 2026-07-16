enum BookingStatus { requested, accepted, confirmed, completed, cancelled }

class StudioModel {
  final String name;
  final String logoAsset;
  final double rating;
  final String since;
  final String photographerId;
  final String? imageUrl;

  const StudioModel({
    required this.name,
    required this.logoAsset,
    required this.rating,
    required this.since,
    this.photographerId = '',
    this.imageUrl,
  });
}

class BookingModel {
  final String id;
  final BookingStatus status;
  final String category;
  final String shootDate;
  final String shootTime;
  final String shootAddress;
  final String bookedOn;
  final List<String> requirements;
  final double requirementCost;
  final double convenienceFee;
  final double platformFee;
  final double gstPercent;
  final StudioModel? studio;
  final List<Map<String, dynamic>> selectedServices;
  final List<Map<String, dynamic>> selectedAddons;

  const BookingModel({
    required this.id,
    required this.status,
    this.category = '',
    required this.shootDate,
    required this.shootTime,
    required this.shootAddress,
    required this.bookedOn,
    required this.requirements,
    required this.requirementCost,
    this.convenienceFee = 450,
    this.platformFee = 10,
    this.gstPercent = 18,
    this.studio,
    this.selectedServices = const [],
    this.selectedAddons = const [],
  });

  double get gstAmount => (requirementCost + convenienceFee + platformFee) * gstPercent / 100;
  double get total => requirementCost + convenienceFee + platformFee + gstAmount;

  factory BookingModel.fromJson(Map<String, dynamic> j) => BookingModel(
        id: j['id'] ?? '',
        status: _statusFrom(j['status'] ?? 'requested'),
        category: j['category'] ?? '',
        shootDate: j['shootDate'] ?? '',
        shootTime: j['shootTime'] ?? '',
        shootAddress: j['shootAddress'] ?? '',
        bookedOn: j['bookedOn'] ?? '',
        requirements: List<String>.from(j['requirements'] ?? []),
        requirementCost: (j['requirementCost'] ?? 0).toDouble(),
        convenienceFee: (j['convenienceFee'] ?? 450).toDouble(),
        platformFee: (j['platformFee'] ?? 10).toDouble(),
        gstPercent: (j['gstPercent'] ?? 18).toDouble(),
        studio: j['photographerName'] != null
            ? StudioModel(
                name: j['photographerName'],
                logoAsset: '',
                rating: (j['photographerRating'] ?? 4.8).toDouble(),
                since: '2022',
                photographerId: j['photographerId'] ?? '',
                imageUrl: j['photographerImageUrl'] as String?,
              )
            : null,
        selectedServices: List<Map<String, dynamic>>.from(j['selectedServices'] ?? []),
        selectedAddons: List<Map<String, dynamic>>.from(j['selectedAddons'] ?? []),
      );

  static BookingStatus _statusFrom(String s) {
    switch (s) {
      case 'accepted':
        return BookingStatus.accepted;
      case 'confirmed':
        return BookingStatus.confirmed;
      case 'completed':
        return BookingStatus.completed;
      case 'cancelled':
        return BookingStatus.cancelled;
      default:
        return BookingStatus.requested;
    }
  }
}
