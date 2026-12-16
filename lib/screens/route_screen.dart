import 'package:flutter/material.dart';

import '../data/attraction_repository.dart';
import '../models/attraction.dart';
import '../models/start_location.dart';
import '../services/planner.dart';
import '../widgets/geo_map.dart';
import 'attraction_screen.dart';

class RouteScreen extends StatefulWidget {
  const RouteScreen({
    super.key,
    required this.startLocation,
    required this.selection,
    this.walk,
  });

  final StartLocation startLocation;
  final Selection selection;
  final Walk? walk;

  @override
  State<RouteScreen> createState() => _RouteScreenState();
}

class _RouteScreenState extends State<RouteScreen> {
  Attraction? selected;
  @override
  Widget build(BuildContext context) {
    final items = widget.selection.items;
    final choice = selected;
    final walk = widget.walk;
    final showTiles = CatalogScope.of(context).showTiles;
    return Scaffold(
      appBar: AppBar(
        title: const Text('GeoAgent'),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.format_list_numbered),
            label: const Text('Места'),
            onPressed: () async {
              final item = await showModalBottomSheet<Attraction>(
                context: context,
                showDragHandle: true,
                builder: (sheet) => SafeArea(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.location_on,
                          color: Color(0xff087246),
                        ),
                        title: Text(widget.startLocation.caption),
                      ),
                      for (final (index, place) in items.indexed)
                        ListTile(
                          leading: CircleAvatar(child: Text('${index + 1}')),
                          title: Text(place.name),
                          selected: choice == place,
                          onTap: () => Navigator.pop(sheet, place),
                        ),
                    ],
                  ),
                ),
              );
              if (mounted && item != null) {
                setState(() => selected = item);
              }
            },
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: LayoutBuilder(
                builder: (context, box) => ListView(
                  children: [
                    Text(
                      walk == null
                          ? 'Достопримечательности Таганрога'
                          : '${(walk.meters / 1000).toStringAsFixed(2)} км · ${(walk.seconds / 60).ceil()} мин пешком',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text('Объектов на карте: ${items.length}'),
                    Text(
                      walk == null
                          ? 'Зелёный маркер — старт'
                          : '${walk.saved ? 'Сохранённый путь' : 'Пешком'} · OSRM / FOSSGIS · без времени осмотра',
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: (box.maxHeight - 205).clamp(245.0, 900.0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: GeoMap(
                          items: items,
                          start: widget.startLocation.point,
                          path: walk?.path ?? const [],
                          showTiles: showTiles,
                          selected: choice,
                          onSelect: (item) => setState(() => selected = item),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      choice?.name ?? 'Выберите место на карте',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: choice == null
                          ? null
                          : () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AttractionScreen(attraction: choice),
                              ),
                            ),
                      child: const Text('Открыть описание объекта'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
