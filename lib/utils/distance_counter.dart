import 'dart:math';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class DistanceCounter {
  static int getDistance(LatLng start, LatLng end, {bool getInMeters = false}) {
    const double earthRadiusKm = 6371; // Radius of Earth in kilometers

    double dLat = _degreesToRadians(end.latitude - start.latitude);
    double dLng = _degreesToRadians(end.longitude - start.longitude);

    double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(start.latitude)) *
            cos(_degreesToRadians(end.latitude)) *
            sin(dLng / 2) *
            sin(dLng / 2);

    double c = 2 * atan2(sqrt(a), sqrt(1 - a));

    double distance = earthRadiusKm * c;

    if (getInMeters) {
      return (distance * 1000).round();
    }

    return distance.round();
  }

  static double _degreesToRadians(double degrees) {
    return degrees * pi / 180;
  }
}
