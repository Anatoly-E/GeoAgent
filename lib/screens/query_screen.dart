import '../models/start_location.dart';

import 'package:flutter/material.dart';

import 'processing_screen.dart';

class QueryScreen extends StatefulWidget {
  const QueryScreen({super.key, required this.startLocation});

  final StartLocation startLocation;

  @override
  State<QueryScreen> createState() => _QueryScreenState();
}

class _QueryScreenState extends State<QueryScreen> {
  final TextEditingController _controller = TextEditingController(
    text:
        'Покажи исторические достопримечательности Таганрога '
        'и построй пешеходный маршрут.',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _buildRoute() {
    final query = _controller.text.trim();

    if (query.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите запрос для построения маршрута')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ProcessingScreen(startLocation: widget.startLocation, query: query),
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
            child: ListView(
              children: [
                const Text(
                  'Что тебе интересно?',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 20),

                Wrap(
                  spacing: 8,
                  children: [
                    for (final example in [
                      'Три места Чехова',
                      'Музеи',
                      'Архитектура',
                      'Все места',
                    ])
                      ActionChip(
                        label: Text(example),
                        onPressed: () => _controller.text = example,
                      ),
                  ],
                ),
                const SizedBox(height: 24),

                Row(
                  children: [
                    const Icon(Icons.place_outlined, color: Color(0xFF227FAF)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Начальная точка: ${widget.startLocation.caption}',
                        style: const TextStyle(color: Colors.blueGrey),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                const Text(
                  'Запрос туриста',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: _controller,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText:
                        'Например: хочу посмотреть '
                        'исторические места поблизости',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                FilledButton(
                  onPressed: _buildRoute,
                  child: const Text('Подобрать места'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
