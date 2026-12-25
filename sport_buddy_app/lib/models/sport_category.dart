class SportCategory {
  const SportCategory({
    required this.id,
    required this.name,
    required this.slug,
    required this.icon,
    this.isActive = true,
  });

  final int id;
  final String name;
  final String slug;
  final String icon;
  final bool isActive;

  factory SportCategory.fromJson(Map<String, dynamic> json) {
    final slug = (json['slug'] ?? '').toString().toLowerCase();
    final name = (json['name'] ?? slug).toString();
    return SportCategory(
      id: (json['id'] as num).toInt(),
      name: name,
      slug: slug,
      icon: (json['icon'] as String?) ?? iconForSlug(slug),
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'slug': slug,
    'icon': icon,
    'is_active': isActive,
  };

  static String iconForSlug(String slug) {
    switch (slug.toLowerCase()) {
      case 'pickleball':
        return '🏓';
      case 'padel':
      case 'tennis':
        return '🎾';
      case 'badminton':
        return '🏸';
      case 'futsal':
      case 'football':
        return '⚽';
      case 'running':
        return '🏃';
      default:
        return '🏅';
    }
  }
}
