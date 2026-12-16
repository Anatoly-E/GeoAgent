import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geoagent/app.dart';

import 'package:geoagent/data/attraction_repository.dart';
import 'package:geoagent/models/attraction.dart';

class TestCatalog extends AttractionRepository {
  @override
  Future<List<Attraction>> load() async => const [
    Attraction(
      id: 1,
      name: 'Каменная лестница',
      description: 'Описание',
      category: 'История',
      latitude: 47.21322,
      longitude: 38.938816,
    ),
    Attraction(
      id: 2,
      name: 'Домик Чехова',
      description: 'Описание',
      category: 'Музей',
      tags: ['музеи'],
      latitude: 47.2073,
      longitude: 38.9317,
    ),
  ];
}

void main() {
  for (final size in const [Size(1024, 900), Size(320, 480), Size(812, 375)]) {
    testWidgets('Walk through six screens at $size', (tester) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        GeoAgentApp(repository: TestCatalog(), showTiles: false),
      );

      Future<void> reveal(Finder target) async {
        if (target.evaluate().isEmpty) {
          final scroll = tester.state<ScrollableState>(
            find.byType(Scrollable).first,
          );
          scroll.position.jumpTo(scroll.position.maxScrollExtent);
          await tester.pumpAndSettle();
        }
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
      }

      Future<void> tap(String label) async {
        final target = find.text(label);
        await reveal(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await tap('Выбрать начальную точку');
      await tap('Центр Таганрога');
      await tap('Подтвердить старт');
      const query = 'Хочу увидеть Каменную лестницу';
      await reveal(find.byType(TextField));
      await tester.enterText(find.byType(TextField), query);
      await tap('Подобрать места');
      await tap('Показать места без маршрута');
      expect(find.byKey(const ValueKey('start')), findsOneWidget);
      expect(find.text('Объектов на карте: 1'), findsOneWidget);
      final marker = find.byKey(const ValueKey('poi-1'));
      await tester.ensureVisible(marker);
      await tester.pumpAndSettle();
      await tester.tap(marker);
      await tester.pumpAndSettle();
      await tap('Открыть описание объекта');
      expect(find.text('Каменная лестница'), findsOneWidget);
      await tap('Вернуться к маршруту');
      await tap('Места');
      final row = find.widgetWithText(ListTile, 'Каменная лестница');
      await reveal(row);
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text(query), findsOneWidget);
    });
  }
}
