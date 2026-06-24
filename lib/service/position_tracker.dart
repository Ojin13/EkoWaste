import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class PositionTracker {
  LatLng currentUserPosition = LatLng(0, 0);
  LocationSettings locationSettings = LocationSettings(
    accuracy: LocationAccuracy.high,
    distanceFilter: 10, // Update the user's position every 10 meters
  );

  PositionTracker() {
    checkPermissions();
  }

  void initTracker() {
    Geolocator.getLastKnownPosition().then((position) {
      if (position != null) {
        currentUserPosition = LatLng(position.latitude, position.longitude);
      }
    });

    // Listen to user location changes and update the user's position
    Geolocator.getPositionStream(locationSettings: locationSettings)
        .listen((position) {
      currentUserPosition = LatLng(position.latitude, position.longitude);
    });
  }

  Future<void> checkPermissions() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.deniedForever) {
      return;
    }

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse) {
      initTracker();
    }
  }

  Future<LatLng> getNewPosition() {
    return Geolocator.getCurrentPosition(locationSettings: locationSettings)
        .then((position) {
      LatLng newPosition = LatLng(position.latitude, position.longitude);
      currentUserPosition = newPosition;
      return newPosition;
    });
  }
}
