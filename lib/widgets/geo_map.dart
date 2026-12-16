import '../models/start_location.dart';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/attraction.dart';

class GeoMap extends StatelessWidget {
  const GeoMap({
    super.key,
    required this.items,
    this.onSelect,
    this.start,
    this.onPick,
    this.path = const [],
    this.selected,
    this.showTiles = true,
  });
  final List<Attraction> items;
  final ValueChanged<Attraction>? onSelect;
  final LatLng? start;
  final ValueChanged<LatLng>? onPick;
  final List<LatLng> path;
  final Attraction? selected;
  final bool showTiles;

  @override
  Widget build(BuildContext context) {
    final points = {
      for (final item in items) item: LatLng(item.latitude!, item.longitude!),
    };
    final bounds = {...points.values, ...path, ?start};
    return FlutterMap(
      options: MapOptions(
        initialCenter: start ?? StartLocation.center.point,
        initialZoom: 14,
        onTap: onPick == null ? null : (_, p) => onPick!(p),
        initialCameraFit: bounds.length < 2
            ? null
            : CameraFit.bounds(
                bounds: LatLngBounds.fromPoints(bounds.toList()),
                padding: const EdgeInsets.fromLTRB(26, 48, 26, 48),
                maxZoom: 16,
              ),
        maxZoom: 19,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
      ),
      children: [
        if (showTiles)
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.geoagent',
            maxNativeZoom: 19,
          ),
        if (path.isNotEmpty)
          PolylineLayer(
            polylines: [
              Polyline(
                points: path,
                strokeWidth: 5,
                color: const Color(0xff1467b6),
                borderStrokeWidth: 2,
                borderColor: Colors.white,
              ),
            ],
          ),
        MarkerLayer(
          markers: [
            if (start != null)
              Marker(
                point: start!,
                alignment: Alignment.topCenter,
                width: 40,
                height: 40,
                child: const IgnorePointer(
                  child: Icon(
                    Icons.location_on,
                    key: ValueKey('start'),
                    size: 40,
                    color: Color(0xff087246),
                    semanticLabel: 'Старт',
                  ),
                ),
              ),
            for (final (index, item) in items.indexed)
              Marker(
                point: points[item]!,
                width: 32,
                height: 32,
                child: Tooltip(
                  message: item.name,
                  child: InkWell(
                    key: ValueKey('poi-${item.id}'),
                    onTap: () => onSelect?.call(item),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: item == selected
                            ? const Color(0xffa14112)
                            : const Color(0xff155983),
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: const [
                          BoxShadow(color: Colors.black38, blurRadius: 4),
                        ],
                      ),
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        Align(
          alignment: Alignment.bottomRight,
          child: Material(
            color: Colors.white,
            child: InkWell(
              onTap: () => launchUrl(
                Uri.parse('https://www.openstreetmap.org/copyright'),
              ),
              child: const Padding(
                padding: EdgeInsets.all(5),
                child: Text(
                  '© OpenStreetMap contributors',
                  style: TextStyle(
                    fontSize: 12,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
