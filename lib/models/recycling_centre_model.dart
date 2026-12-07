class RecyclingCentre {
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;

  /// Category ids accepted at this centre.
  final List<String> acceptedCategoryIds;
  final String openingHours;
  final String phone;
  final bool isOpenNow;
  final double rating;

  /// Filled in by MapsService from the user's current position.
  final double distanceKm;

  const RecyclingCentre({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.acceptedCategoryIds,
    required this.openingHours,
    required this.phone,
    required this.isOpenNow,
    required this.rating,
    this.distanceKm = 0,
  });

  RecyclingCentre withDistance(double km) => RecyclingCentre(
        id: id,
        name: name,
        address: address,
        latitude: latitude,
        longitude: longitude,
        acceptedCategoryIds: acceptedCategoryIds,
        openingHours: openingHours,
        phone: phone,
        isOpenNow: isOpenNow,
        rating: rating,
        distanceKm: km,
      );
}
