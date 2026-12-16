import 'package:flutter/material.dart';

import '../models/start_location.dart';
import '../services/planner.dart';
import '../data/attraction_repository.dart';
import 'route_screen.dart';

class ProcessingScreen extends StatefulWidget {
  const ProcessingScreen({
    super.key,
    required this.startLocation,
    required this.query,
    this.router,
  });
  final StartLocation startLocation;
  final String query;
  final WalkingRouter? router;
  @override
  State<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends State<ProcessingScreen> {
  late Future<Selection> result;
  bool busy = false;
  bool failed = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    result = load();
  }

  Future<Selection> load() async {
    final catalog = await CatalogScope.of(context).repository.load();
    return selectPlaces(widget.query, catalog, widget.startLocation.point);
  }

  void open(Selection selection, [Walk? walk]) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => RouteScreen(
          startLocation: widget.startLocation,
          selection: selection,
          walk: walk,
        ),
      ),
    );
  }

  Future<void> buildWalk(Selection selection) async {
    setState(() {
      busy = true;
      failed = false;
    });
    try {
      final walk = await (widget.router?.calculate ?? walkingRoute)([
        widget.startLocation.point,
        ...selection.items.map((a) => a.point),
      ]);
      if (mounted) {
        open(selection, walk);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          failed = true;
          busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Подбор мест')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: FutureBuilder<Selection>(
            future: result,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return TextButton(
                  onPressed: () => setState(() {
                    result = load();
                  }),
                  child: const Text('Не удалось загрузить каталог. Повторить'),
                );
              }
              final selection = snapshot.data;
              if (selection == null) {
                return const Center(child: CircularProgressIndicator());
              }
              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    widget.query,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Text(widget.startLocation.caption),
                  const Divider(height: 28),
                  if (selection.items.isEmpty)
                    const Text(
                      'Совпадений нет. Попробуйте «Музеи», «Архитектура» или «Все места».',
                    )
                  else ...[
                    Text(
                      selection.reason,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Text(
                      'Приоритет у совпадений по теме, затем у ближайшего места по прямой.',
                    ),
                    for (final (index, item) in selection.items.indexed)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(child: Text('${index + 1}')),
                        title: Text(item.name),
                      ),
                    const Divider(),
                    const Text(
                      'Для расчёта пути координаты старта и мест будут отправлены на routing.openstreetmap.de (OSRM).',
                    ),
                    const SizedBox(height: 10),
                    if (failed)
                      const Text(
                        'Не удалось рассчитать путь. Повторите попытку или откройте карту мест.',
                      ),
                    FilledButton(
                      onPressed: busy ? null : () => buildWalk(selection),
                      child: Text(
                        busy ? 'Рассчитываем путь…' : 'Построить маршрут',
                      ),
                    ),
                    OutlinedButton(
                      onPressed: busy ? null : () => open(selection),
                      child: const Text('Показать места без маршрута'),
                    ),
                  ],
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Изменить запрос'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}
