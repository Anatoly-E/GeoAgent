import 'data/attraction_repository.dart';

import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'screens/home_screen.dart';

class GeoAgentApp extends StatelessWidget {
  const GeoAgentApp({
    super.key,
    this.repository = const AttractionRepository(),
    this.showTiles = true,
  });
  final AttractionRepository repository;
  final bool showTiles;

  @override
  Widget build(BuildContext context) {
    return CatalogScope(
      repository: repository,
      showTiles: showTiles,
      child: MaterialApp(
        title: 'GeoAgent',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const HomeScreen(),
      ),
    );
  }
}
