import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../models/start_location.dart';
import '../services/location_service.dart';
import '../data/attraction_repository.dart';
import '../widgets/geo_map.dart';
import 'query_screen.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key, this.locate = currentPoint});
  final Future<LatLng> Function() locate;
  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  StartLocation? start;
  String? error;
  bool busy = false;
  int revision = 0;
  void choose(StartLocation value) {
    setState(() {
      busy = false;
      start = StartLocation.contains(value.point) ? value : null;
      error = start == null
          ? 'За пределами центра Таганрога. Выберите точку на карте или центр города.'
          : null;
      revision++;
    });
  }

  Future<void> locate() async {
    final request = ++revision;
    setState(() {
      busy = true;
      error = null;
      start = null;
    });
    try {
      final p = await widget.locate();
      if (mounted && request == revision) {
        choose(StartLocation('Моя геопозиция', p));
      }
    } catch (_) {
      if (mounted && request == revision) {
        setState(() {
          busy = false;
          error = 'Геопозиция недоступна. Проверьте разрешение или выберите старт вручную.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final choice = start;
    return Scaffold(
      appBar: AppBar(title: const Text('Откуда начнём прогулку?')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: LayoutBuilder(
              builder: (context, box) => ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  const Text(
                    'Нажмите на карту, чтобы поставить или переместить зелёный маркер.',
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: (box.maxHeight - 255).clamp(240.0, 720.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: GeoMap(
                        key: ValueKey(
                          choice?.label == 'Точка на карте'
                              ? 'manual'
                              : revision.toString(),
                        ),
                        items: const [],
                        showTiles: CatalogScope.of(context).showTiles,
                        start: choice?.point,
                        onPick: (p) =>
                            choose(StartLocation('Точка на карте', p)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    error ??
                        choice?.caption ??
                        (busy
                            ? 'Определяем местоположение…'
                            : 'Старт не выбран'),
                    style: TextStyle(
                      color: error != null
                          ? Theme.of(context).colorScheme.error
                          : null,
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: busy ? null : locate,
                    icon: const Icon(Icons.my_location),
                    label: const Text('Использовать мою геопозицию'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => choose(StartLocation.center),
                    icon: const Icon(Icons.location_city),
                    label: const Text('Центр Таганрога'),
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: choice == null
                        ? null
                        : () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  QueryScreen(startLocation: choice),
                            ),
                          ),
                    child: const Text('Подтвердить старт'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
