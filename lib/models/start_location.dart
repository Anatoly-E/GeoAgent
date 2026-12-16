import 'package:latlong2/latlong.dart';

class StartLocation {
  const StartLocation(this.label, this.point);
  final String label;
  final LatLng point;
  static const center = StartLocation(
    'Центр Таганрога',
    LatLng(47.212271, 38.927805),
  );
  static bool contains(LatLng p) =>
      p.latitude >= 47.19 &&
      p.latitude <= 47.23 &&
      p.longitude >= 38.90 &&
      p.longitude <= 38.96;
  String get caption =>
      '$label · ${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}';
}
