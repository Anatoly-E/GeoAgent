import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geoagent/screens/location_screen.dart';
import 'package:geoagent/data/attraction_repository.dart';
import 'package:geoagent/widgets/geo_map.dart';
import 'package:latlong2/latlong.dart';

void main() {
  for (final mode in ['success', 'outside', 'denied']) {
    testWidgets('Location $mode and manual override', (tester) async {
      await tester.pumpWidget(
        CatalogScope(
          repository: const AttractionRepository(),
          showTiles: false,
          child: MaterialApp(
            home: LocationScreen(
              locate: () async {
                if (mode == 'denied') {
                  throw Exception();
                }
                return mode == 'outside'
                    ? const LatLng(55, 37)
                    : const LatLng(47.211, 38.93);
              },
            ),
          ),
        ),
      );
      await tester.tap(find.text('Использовать мою геопозицию'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('start')),
        mode == 'success' ? findsOneWidget : findsNothing,
      );
      if (mode == 'outside') {
        expect(find.textContaining('За пределами'), findsOneWidget);
      }
      if (mode == 'denied') {
        expect(find.textContaining('недоступна'), findsOneWidget);
      }
      await tester.tap(find.byType(GeoMap));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(find.textContaining('Точка на карте'), findsOneWidget);
      expect(find.byKey(const ValueKey('start')), findsOneWidget);
    });
  }
}
