import 'package:flutter/services.dart';

import 'dart:convert';

import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;

import '../models/attraction.dart';

extension Position on Attraction {
  LatLng get point => LatLng(latitude!, longitude!);
}

class Selection {
  const Selection(this.items, this.reason);
  final List<Attraction> items;
  final String reason;
}

Selection selectPlaces(String text, List<Attraction> all, LatLng start) {
  final q = text.toLowerCase().replaceAll('ё', 'е');
  const topics = {
    'чехов': 'чехов',
    'музеи': 'музе',
    'история': 'истори|старин',
    'архитектура': 'архитектур|особняк|здани|дворц',
    'памятники': 'памятник|монумент',
    'литература': 'литератур|поэт|писател',
    'набережная': 'набережн|мор[еяю]|побереж',
    'театр': 'театр',
    'культура': 'культур',
  };
  const names = {
    'лестниц': 1,
    'домик': 2,
    'алферак': 3,
    'пушкин(?!ск)': 4,
    'лавк': 5,
    'раневск': 10,
    'петр[уа]': 8,
  };
  final ids = names.entries
      .where((e) => RegExp(e.key).hasMatch(q))
      .map((e) => e.value)
      .toSet();
  final tags = topics.keys
      .where((tag) => RegExp(topics[tag]!).hasMatch(q))
      .toList();
  const numbers = {
    'один': 1,
    'одно': 1,
    'одну': 1,
    'две': 2,
    'два': 2,
    'три': 3,
    'четыре': 4,
    'пять': 5,
    'шесть': 6,
    'семь': 7,
    'восемь': 8,
    'девять': 9,
    'десять': 10,
  };
  final words = q.split(RegExp('[^а-я0-9]+'));
  final limit =
      words
          .map((w) => numbers[w] ?? int.tryParse(w))
          .whereType<int>()
          .firstOrNull ??
      all.length;
  final general = RegExp('прогул|погуля|достопримечательн|все места|поблизости')
      .hasMatch(q);
  int score(Attraction a) => tags.where(a.tags.contains).length;
  final pool = all
      .where(
        (a) => ids.isNotEmpty
            ? ids.contains(a.id)
            : tags.isEmpty
            ? general
            : score(a) > 0,
      )
      .toList();
  final result = <Attraction>[];
  var here = start;
  const distance = Distance();
  while (pool.isNotEmpty && result.length < limit) {
    pool.sort((a, b) {
      final rank = score(b).compareTo(score(a));
      return rank != 0
          ? rank
          : distance(here, a.point).compareTo(distance(here, b.point));
    });
    final next = pool.removeAt(0);
    result.add(next);
    here = next.point;
  }
  return Selection(
    result,
    ids.isNotEmpty
        ? 'По названию'
        : tags.isEmpty
        ? 'Обзорная прогулка'
        : 'Темы: ${tags.join(', ')}',
  );
}

class Walk {
  const Walk(this.path, this.meters, this.seconds, {this.saved = false});
  final bool saved;
  final List<LatLng> path;
  final double meters, seconds;
  factory Walk.parse(String body) {
    final data = jsonDecode(body);
    if (data['code'] != 'Ok') {
      throw const FormatException();
    }
    final route = data['routes'][0];
    final path = (route['geometry']['coordinates'] as List)
        .map((p) => LatLng((p[1] as num).toDouble(), (p[0] as num).toDouble()))
        .toList();
    if (path.length < 2) {
      throw const FormatException();
    }
    return Walk(
      path,
      (route['distance'] as num).toDouble(),
      (route['duration'] as num).toDouble(),
    );
  }
}

const savedStops =
    '38.927805,47.212271;38.92265,47.210317;38.922233,47.215767;38.918183,47.21585';
Future<Walk> savedWalk() async {
  final walk = Walk.parse(
    await rootBundle.loadString('assets/data/chekhov_walk.json'),
  );
  return Walk(walk.path, walk.meters, walk.seconds, saved: true);
}

final walkingRoute = WalkingRouter().calculate;

class WalkingRouter {
  WalkingRouter({this.get = http.get, this.now = DateTime.now});
  final Future<http.Response> Function(Uri) get;
  final DateTime Function() now;
  DateTime? _lastCall;
  Future<Walk> calculate(List<LatLng> points) async {
    final last = _lastCall;
    if (last != null && now().difference(last) < const Duration(seconds: 1)) {
      throw StateError('Rate limit');
    }
    _lastCall = now();
    final coords = points.map((p) => '${p.longitude},${p.latitude}').join(';');
    final uri = Uri.https(
      'routing.openstreetmap.de',
      '/routed-foot/route/v1/driving/$coords',
      {'overview': 'full', 'geometries': 'geojson'},
    );
    try {
      final response = await get(uri).timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) {
        throw const FormatException();
      }
      return Walk.parse(response.body);
    } catch (_) {
      if (coords == savedStops) {
        return savedWalk();
      }
      rethrow;
    }
  }
}
