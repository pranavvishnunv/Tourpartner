class District {
  final String id; // document id
  final String name;
  final String? imageUrl;
  final String? description;

  District({required this.id, required this.name, this.imageUrl, this.description});

  factory District.fromMap(String id, Map<String, dynamic> data) {
    return District(
      id: id,
      name: data['name'] ?? id,
      imageUrl: data['imageUrl'],
      description: data['description'],
    );
  }
}