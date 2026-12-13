import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geoagent/app.dart';

void main() {
  testWidgets('GeoAgent displays home screen', (tester) async {
    await tester.pumpWidget(const GeoAgentApp());

    expect(find.text('GeoAgent'), findsOneWidget);
    expect(find.text('Куда отправимся?'), findsOneWidget);

    expect(
      find.widgetWithText(FilledButton, 'Выбрать начальную точку'),
      findsOneWidget,
    );
  });
}
