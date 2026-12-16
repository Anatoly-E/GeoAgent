import 'package:flutter/widgets.dart';

import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/attraction.dart';

class AttractionRepository {
  const AttractionRepository();
  Future<List<Attraction>> load() async {
    final raw = await rootBundle.loadString('assets/data/attractions.json');
    final rows = jsonDecode(raw) as List;
    return rows
        .cast<Map<String, dynamic>>()
        .map(Attraction.fromJson)
        .toList(growable: false);
  }
}

class CatalogScope extends InheritedWidget {
  const CatalogScope({
    required this.repository,
    required this.showTiles,
    required super.child,
    super.key,
  });
  final AttractionRepository repository;
  final bool showTiles;

  static CatalogScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CatalogScope>()!;

  @override
  bool updateShouldNotify(CatalogScope oldWidget) =>
      repository != oldWidget.repository || showTiles != oldWidget.showTiles;
}
