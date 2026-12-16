class Attraction {
  const Attraction({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    this.latitude,
    this.longitude,
    this.tags = const [],
    this.source,
  });

  factory Attraction.fromJson(Map<String, dynamic> json) => Attraction(
    id: json['id'] as int,
    name: json['name'] as String,
    category: json['category'] as String,
    description: json['description'] as String,
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    tags: List<String>.unmodifiable(json['tags'] as List),
    source: json['source'] as String,
  );

  final double? latitude;
  final double? longitude;
  final List<String> tags;
  final String? source;

  final int id;
  final String name;
  final String category;
  final String description;
}
