class Category {
  final String id;
  final String name;
  final String? notes;

  const Category({required this.id, required this.name, this.notes});

  factory Category.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] as Map<String, dynamic>? ?? {};
    return Category(
      id: json['id'] as String,
      name: attrs['name'] as String? ?? 'Unnamed',
      notes: attrs['notes'] as String?,
    );
  }
}
