import 'package:flutter/material.dart';

import 'query_screen.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  String? selectedLocation;

  void selectLocation(String location) {
    setState(() {
      selectedLocation = location;
    });

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QueryScreen(startLocation: location),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('GeoAgent')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Откуда начнём прогулку?',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 20),

                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDDECE7),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.location_on_outlined,
                        size: 72,
                        color: Color(0xFF227FAF),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Способ выбора',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
                const SizedBox(height: 12),

                FilledButton(
                  onPressed: () {
                    selectLocation('Центр Таганрога');
                  },
                  child: const Text('Использовать мою геопозицию'),
                ),

                const SizedBox(height: 10),

                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF369474),
                  ),
                  onPressed: () {
                    selectLocation('Центр Таганрога');
                  },
                  child: const Text('Выбрать точку на карте'),
                ),

                if (selectedLocation != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Начальная точка: $selectedLocation',
                    style: const TextStyle(
                      color: Color(0xFF227FAF),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],

                const SizedBox(height: 16),
                const Text(
                  'В демонстрационной версии используется '
                  'условная точка в историческом центре города.',
                  style: TextStyle(color: Colors.blueGrey, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
