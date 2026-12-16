import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

Future<LatLng> currentPoint() async {
  final p = await Geolocator.getCurrentPosition().timeout(
    const Duration(seconds: 15),
  );
  return LatLng(p.latitude, p.longitude);
}
