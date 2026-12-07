import 'dart:math';

class LatLngPoint {
  final double latitude;
  final double longitude;
  const LatLngPoint(this.latitude, this.longitude);
}

/// Location & maps contract (Google Maps Platform).
///
/// Phase 2: `GoogleMapsService` uses geolocator for the device position,
/// renders `GoogleMap` with centre markers, and opens directions via the
/// Maps URLs API. The UI only depends on this interface.
abstract class MapsService {
  Future<LatLngPoint> getCurrentLocation();
  double distanceKm(LatLngPoint a, LatLngPoint b);
  Uri directionsUri(LatLngPoint destination);
  Future<String> reverseGeocode(LatLngPoint point);
}

class MockMapsService implements MapsService {
  /// Seksyen 3, Shah Alam.
  static const home = LatLngPoint(3.0733, 101.5185);

  @override
  Future<LatLngPoint> getCurrentLocation() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return home;
  }

  @override
  double distanceKm(LatLngPoint a, LatLngPoint b) {
    const r = 6371.0;
    double rad(double d) => d * pi / 180;
    final dLat = rad(b.latitude - a.latitude);
    final dLng = rad(b.longitude - a.longitude);
    final h = sin(dLat / 2) * sin(dLat / 2) +
        cos(rad(a.latitude)) *
            cos(rad(b.latitude)) *
            sin(dLng / 2) *
            sin(dLng / 2);
    return 2 * r * asin(sqrt(h));
  }

  @override
  Uri directionsUri(LatLngPoint d) => Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=${d.latitude},${d.longitude}',
      );

  @override
  Future<String> reverseGeocode(LatLngPoint point) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return 'Seksyen 3, 40000 Shah Alam, Selangor';
  }
}
