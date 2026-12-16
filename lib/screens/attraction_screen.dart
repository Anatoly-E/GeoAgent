import 'package:flutter/material.dart';

import '../models/attraction.dart';

class AttractionScreen extends StatelessWidget {
  const AttractionScreen({super.key, required this.attraction});

  final Attraction attraction;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('GeoAgent')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.museum_outlined,
                  size: 48,
                  color: Color(0xff227faf),
                ),
                const SizedBox(height: 16),
                Text(
                  attraction.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 24),

                Text(
                  attraction.category,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  attraction.description,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: Color(0xff394e5a),
                  ),
                ),

                const SizedBox(height: 24),

                Wrap(
                  spacing: 8,
                  children: [
                    for (final tag in attraction.tags) Chip(label: Text(tag)),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF369474),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Вернуться к маршруту'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
