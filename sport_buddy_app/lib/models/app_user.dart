class AppUser {
  const AppUser({
    required this.id,
    required this.fullName,
    this.email = '',
    this.role = 'member',
    this.isSuspended = false,
    this.location = '',
    this.skillLevel = 'Beginner',
    this.availability = 'Weeknights & Weekends',
    this.favouriteSportIds = const [],
    this.avatarUrl,
    this.bio = '',
    this.isDiscoverable = true,
  });

  final String id;
  final String fullName;
  final String email;
  final String role;
  final bool isSuspended;
  final String location;
  final String skillLevel;
  final String availability;
  final List<int> favouriteSportIds;
  final String? avatarUrl;
  final String bio;
  final bool isDiscoverable;

  String get firstName {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return 'Player';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'SB';
    return parts
        .take(2)
        .map((p) => String.fromCharCode(p.runes.first).toUpperCase())
        .join();
  }

  AppUser copyWith({
    String? fullName,
    String? email,
    String? role,
    bool? isSuspended,
    String? location,
    String? skillLevel,
    String? availability,
    List<int>? favouriteSportIds,
    String? avatarUrl,
    String? bio,
    bool? isDiscoverable,
  }) {
    return AppUser(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      role: role ?? this.role,
      isSuspended: isSuspended ?? this.isSuspended,
      location: location ?? this.location,
      skillLevel: skillLevel ?? this.skillLevel,
      availability: availability ?? this.availability,
      favouriteSportIds: favouriteSportIds ?? this.favouriteSportIds,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      isDiscoverable: isDiscoverable ?? this.isDiscoverable,
    );
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final rawFavs = json['favourite_sport_ids'];
    final favs = rawFavs is List
        ? rawFavs.whereType<num>().map((e) => e.toInt()).toList()
        : <int>[];
    return AppUser(
      id: json['id']?.toString() ?? '',
      fullName: (json['full_name'] ?? 'Sport Buddy Player').toString(),
      email: (json['email'] ?? '').toString(),
      role: (json['role'] ?? 'member').toString(),
      isSuspended: json['is_suspended'] as bool? ?? false,
      location: (json['location'] ?? '').toString(),
      skillLevel: (json['skill_level'] ?? 'Beginner').toString(),
      availability: (json['availability'] ?? 'Weeknights & Weekends')
          .toString(),
      favouriteSportIds: favs,
      avatarUrl: json['avatar_url'] as String?,
      bio: (json['bio'] ?? '').toString(),
      isDiscoverable: json['is_discoverable'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'full_name': fullName,
    'email': email,
    'role': role,
    'is_suspended': isSuspended,
    'location': location,
    'skill_level': skillLevel,
    'availability': availability,
    'favourite_sport_ids': favouriteSportIds,
    'avatar_url': avatarUrl,
    'bio': bio,
    'is_discoverable': isDiscoverable,
  };
}
