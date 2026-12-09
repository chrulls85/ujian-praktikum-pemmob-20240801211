import 'package:geolocator/geolocator.dart';

class LocationService {
  // Koordinat fallback kampus (Universitas Esa Unggul Bekasi)
  static const double fallbackLat = -6.2269;
  static const double fallbackLng = 107.0012;

  Future<List<double>> getCurrentCoordinates() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return [fallbackLat, fallbackLng];
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          return [fallbackLat, fallbackLng];
        }
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 5),
        ),
      );
      return [position.latitude, position.longitude];
    } catch (_) {
      return [fallbackLat, fallbackLng];
    }
  }
}
