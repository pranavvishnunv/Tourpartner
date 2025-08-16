class Place {
  final String id;
  final String name;
  final String type; // 'tourist' | 'restaurant' | 'tea'
  final String district;
  final String description;
  final double lat;
  final double lng;
  final String? imageUrl;
  final String createdBy;
  final String status; // 'pending' | 'approved' | 'rejected'

  Place({
    required this.id,
    required this.name,
    required this.type,
    required this.district,
    required this.description,
    required this.lat,
    required this.lng,
    required this.createdBy,
    required this.status,
    this.imageUrl,
  });

  Map<String, dynamic> toMap() => {
        'name': name,
        'type': type,
        'district': district,
        'description': description,
        'lat': lat,
        'lng': lng,
        'imageUrl': imageUrl,
        'createdBy': createdBy,
        'status': status,
        'createdAt': DateTime.now().toIso8601String(),
      };

  factory Place.fromMap(String id, Map<String, dynamic> d) => Place(
        id: id,
        name: d['name'] ?? '',
        type: d['type'] ?? 'tourist',
        district: d['district'] ?? '',
        description: d['description'] ?? '',
        lat: (d['lat'] as num).toDouble(),
        lng: (d['lng'] as num).toDouble(),
        imageUrl: d['imageUrl'],
        createdBy: d['createdBy'] ?? '',
        status: d['status'] ?? 'pending',
      );
}