@TestOn("vm")
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:geoagent/data/attraction_repository.dart';

import 'package:geoagent/services/planner.dart';
import 'package:geoagent/models/start_location.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Taganrog catalog contains unique, tagged local attractions', () async {
    final items = await AttractionRepository().load();
    expect(items.length, greaterThanOrEqualTo(10));
    expect(items.map((item) => item.id).toSet(), hasLength(items.length));
    for (final item in items) {
      expect(item.latitude, inInclusiveRange(47.19, 47.23));
      expect(item.longitude, inInclusiveRange(38.90, 38.96));
      expect(item.tags, isNotEmpty);
      expect(item.name, isNotEmpty);
      expect(item.description, isNotEmpty);
      expect(item.category, isNotEmpty);
    }
  });

  test('Thematic selection and quantities', () async {
    final all = await const AttractionRepository().load();
    for (final entry in {
      'Три места Чехова': 3,
      'музеи': 5,
      '2 памятника': 2,
      'Каменная лестница': 1,
      'все места': 10,
      'места на набережной': 2,
      'театр': 1,
      'Раневская': 1,
      'зоопарк': 0,
      'Дворец Алфераки': 1,
    }.entries) {
      final result = selectPlaces(entry.key, all, StartLocation.center.point);
      expect(result.items, hasLength(entry.value), reason: entry.key);
    }
  });

  test('Saved OSRM walk matches center and selected Chekhov stops', () async {
    final start = StartLocation.center.point;
    final selection = selectPlaces(
      'Три места Чехова',
      await const AttractionRepository().load(),
      start,
    );
    expect(
      [
        start,
        ...selection.items.map((a) => a.point),
      ].map((p) => '${p.longitude},${p.latitude}').join(';'),
      savedStops,
    );
    final walk = await savedWalk();
    expect(walk.meters, closeTo(1821, 2));
    expect(walk.path.first, start);
    expect(walk.seconds, greaterThan(0));
  });
}
