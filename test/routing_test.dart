import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geoagent/data/attraction_repository.dart';
import 'package:geoagent/models/start_location.dart';
import 'package:geoagent/screens/processing_screen.dart';
import 'package:geoagent/services/planner.dart';
import 'package:geoagent/widgets/geo_map.dart';
import 'package:http/http.dart' as http;

import 'flow_test.dart' show TestCatalog;

void main() {
  testWidgets('OSRM error, retry and path display', (tester) async {
    final calls = <Uri>[];
    final router = WalkingRouter(
      now: tester.binding.clock.now,
      get: (uri) async {
        calls.add(uri);
        if (calls.length == 1) {
          return http.Response('unavailable', 503);
        }
        return http.Response(
          '{"code":"Ok","routes":[{"geometry":{"coordinates":[[38.927805,47.212271],[38.93,47.209],[38.9317,47.2073]]},"distance":848,"duration":680}]}',
          200,
        );
      },
    );
    await tester.binding.setSurfaceSize(const Size(1024, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      CatalogScope(
        repository: TestCatalog(),
        showTiles: false,
        child: MaterialApp(
          home: ProcessingScreen(
            startLocation: StartLocation.center,
            query: 'Музеи',
            router: router,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(calls, isEmpty);
    await tester.tap(find.text('Построить маршрут'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Не удалось рассчитать'), findsOneWidget);
    expect(
      calls.single.path,
      '/routed-foot/route/v1/driving/38.927805,47.212271;38.9317,47.2073',
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.text('Построить маршрут'));
    await tester.pumpAndSettle();
    expect(find.textContaining('12 мин пешком'), findsOneWidget);
    final map = tester.widget<GeoMap>(find.byType(GeoMap));
    expect(map.path, hasLength(3));
    expect(map.path.last.latitude, 47.2073);
    expect(map.items.single.id, 2);
  });
  test('Reject empty routing geometry', () {
    expect(
      () => Walk.parse(
        '{"code":"Ok","routes":[{"geometry":{"coordinates":[]}}]}',
      ),
      throwsFormatException,
    );
  });
}
