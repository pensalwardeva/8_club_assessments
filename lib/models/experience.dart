class Experience {
  final int id;
  final String name;
  final String tagline;
  final String imageUrl;

  Experience({required this.id, required this.name, required this.tagline, required this.imageUrl});

  factory Experience.fromJson(Map<String, dynamic> json) {
    return Experience(
      id: json['id'],
      name: json['name'],
      tagline: json['tagline'],
      imageUrl: json['image_url'],
    );
  }
}