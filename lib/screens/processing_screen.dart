import 'dart:async';

import 'package:flutter/material.dart';

import 'route_screen.dart';

class ProcessingScreen extends StatefulWidget {
  const ProcessingScreen({
    super.key,
    required this.startLocation,
    required this.query,
  });

  final String startLocation;
  final String query;

  @override
  State<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends State<ProcessingScreen> {
  int _completedSteps = 0;
  Timer? _timer;

  final List<String> _steps = const [
    'Интерпретация запроса',
    'Подбор исторических объектов',
    'Расчёт пешеходного маршрута',
    'Проверка результата',
  ];

  @override
  void initState() {
    super.initState();
    _startProcessing();
  }

  void _startProcessing() {
    _timer = Timer.periodic(const Duration(milliseconds: 650), (timer) {
      if (!mounted) return;

      setState(() {
        _completedSteps++;
      });

      if (_completedSteps >= _steps.length) {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _completedSteps >= _steps.length;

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
                  'GeoAgent обрабатывает запрос',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),

                const SizedBox(height: 12),

                Text(
                  widget.query,
                  style: const TextStyle(color: Colors.blueGrey, fontSize: 14),
                ),

                const SizedBox(height: 24),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEBF5F8),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: List.generate(_steps.length, (index) {
                      final completed = index < _completedSteps;
                      final active = index == _completedSteps;

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Row(
                          children: [
                            if (completed)
                              const Icon(
                                Icons.check_circle,
                                color: Color(0xFF369474),
                              )
                            else if (active)
                              const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                ),
                              )
                            else
                              const Icon(
                                Icons.radio_button_unchecked,
                                color: Colors.blueGrey,
                              ),

                            const SizedBox(width: 14),

                            Expanded(
                              child: Text(
                                '${index + 1}. ${_steps[index]}',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: completed || active
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ),

                const SizedBox(height: 24),

                if (isCompleted) ...[
                  const Row(
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        color: Color(0xFF369474),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Демонстрационная обработка завершена',
                          style: TextStyle(
                            color: Color(0xFF369474),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  FilledButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => RouteScreen(
                            startLocation: widget.startLocation,
                            query: widget.query,
                          ),
                        ),
                      );
                    },
                    child: const Text('Посмотреть результат'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
