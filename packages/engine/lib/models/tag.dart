class Tag {
  final String id;
  final String name;
  final String? description;

  const Tag({required this.id, required this.name, this.description});

  factory Tag.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] as Map<String, dynamic>? ?? {};
    return Tag(
      id: json['id'] as String,
      name: attrs['tag'] as String? ?? attrs['name'] as String? ?? '',
      description: attrs['description'] as String?,
    );
  }
}
