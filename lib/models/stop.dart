class Stop {
  final String name;
  final String time; // e.g., '9:00 AM'
  final double lat;
  final double lng;

  Stop({required this.name, required this.time, required this.lat, required this.lng});

  factory Stop.fromMap(Map<String, dynamic> map) => Stop(
        name: map['name'] ?? '',
        time: map['time'] ?? '',
        lat: (map['lat'] as num).toDouble(),
        lng: (map['lng'] as num).toDouble(),
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'time': time,
        'lat': lat,
        'lng': lng,
      };
}