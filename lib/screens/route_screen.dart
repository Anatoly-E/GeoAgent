import 'package:flutter/material.dart';

import '../data/demo_attractions.dart';
import 'attraction_screen.dart';

class RouteScreen extends StatefulWidget {
  const RouteScreen({
    super.key,
    required this.startLocation,
    required this.query,
  });

  final String startLocation;
  final String query;

  @override
  State<RouteScreen> createState() => _RouteScreenState();
}

class _RouteScreenState extends State<RouteScreen> {
  int? _selectedPoint;

  void _selectPoint(int index) {
    setState(() {
      _selectedPoint = index;
    });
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
                  'Маршрут построен',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),

                const SizedBox(height: 12),

                Text(
                  'Старт: ${widget.startLocation}',
                  style: const TextStyle(color: Colors.blueGrey),
                ),

                const SizedBox(height: 20),

                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDDECE7),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final points = [
                          const Offset(0.15, 0.80),
                          const Offset(0.32, 0.65),
                          const Offset(0.48, 0.44),
                          const Offset(0.70, 0.32),
                          const Offset(0.84, 0.16),
                        ];

                        return Stack(
                          children: [
                            CustomPaint(
                              size: Size(
                                constraints.maxWidth,
                                constraints.maxHeight,
                              ),
                              painter: _RoutePainter(points),
                            ),

                            ...List.generate(points.length, (index) {
                              final point = points[index];

                              final left = point.dx * constraints.maxWidth - 13;
                              final top = point.dy * constraints.maxHeight - 13;

                              return Positioned(
                                left: left,
                                top: top,
                                child: GestureDetector(
                                  onTap: () {
                                    if (index == 0) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Начальная точка маршрута',
                                              ),
                                            ),
                                          );
                                    } else {
                                      _selectPoint(index - 1);
                                    }
                                  },
                                  child: Container(
                                    width: 26,
                                    height: 26,
                                    decoration: BoxDecoration(
                                      color: index == 0
                                          ? const Color(0xFF369474)
                                          : const Color(0xFF227FAF),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 3,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ],
                        );
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  '4 достопримечательности · пешком',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),

                const SizedBox(height: 10),

                if (_selectedPoint != null)
                  Text(
                    'Выбрано: ${demoAttractions[_selectedPoint!].name}',
                    style: const TextStyle(
                      color: Color(0xFF227FAF),
                      fontWeight: FontWeight.w600,
                    ),
                  )
                else
                  const Text(
                    'Выберите точку на схеме маршрута',
                    style: TextStyle(color: Colors.blueGrey),
                  ),

                const SizedBox(height: 16),

                FilledButton(
                  onPressed: _selectedPoint == null
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AttractionScreen(
                                attraction: demoAttractions[_selectedPoint!],
                              ),
                            ),
                          );
                        },
                  child: const Text('Открыть описание объекта'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  const _RoutePainter(this.points);

  final List<Offset> points;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF227FAF)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path();

    for (int i = 0; i < points.length; i++) {
      final position = Offset(
        points[i].dx * size.width,
        points[i].dy * size.height,
      );

      if (i == 0) {
        path.moveTo(position.dx, position.dy);
      } else {
        path.lineTo(position.dx, position.dy);
      }
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _RoutePainter oldDelegate) => false;
}
