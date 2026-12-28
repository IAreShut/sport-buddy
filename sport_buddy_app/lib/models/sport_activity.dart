class SportActivity {
  const SportActivity({
    required this.id,
    required this.title,
    required this.sportId,
    required this.location,
    required this.startsAt,
    required this.maxPlayers,
    required this.status,
    required this.createdBy,
    this.hostName = 'Community Host',
    this.description = '',
    this.latitude,
    this.longitude,
    this.joinedCount = 0,
    this.isJoinedByMe = false,
    this.createdAt,
  });

  final int id;
  final String title;
  final int sportId;
  final String location;
  final DateTime startsAt;
  final int maxPlayers;
  final String status;
  final String createdBy;
  final String hostName;
  final String description;
  final double? latitude;
  final double? longitude;
  final int joinedCount;
  final bool isJoinedByMe;
  final DateTime? createdAt;

  int get spotsLeft =>
      maxPlayers <= 0 ? 0 : (maxPlayers - joinedCount).clamp(0, maxPlayers);

  bool get isPending => status == 'pending';

  bool get isRejected => status == 'rejected';

  bool get isActive => status == 'open' || status == 'full';

  bool get isPast => !startsAt.isAfter(DateTime.now());

  bool get isUpcoming => isActive && !isPast;

  String get effectiveStatus => isPast && isActive ? 'ended' : status;

  bool get isFull =>
      maxPlayers <= 0 || status == 'full' || joinedCount >= maxPlayers;

  bool get isJoinable => status == 'open' && !isFull && !isPast;

  bool get isAlmostFull =>
      status != 'cancelled' &&
      status != 'completed' &&
      status != 'pending' &&
      status != 'rejected' &&
      !isPast &&
      !isFull &&
      spotsLeft <= 2 &&
      spotsLeft > 0;

  String get badgeLabel {
    if (status == 'pending') return 'Pending Approval';
    if (status == 'rejected') return 'Rejected';
    if (status == 'cancelled') return 'Cancelled';
    if (status == 'completed') return 'Completed';
    if (isPast && isActive) return 'Ended';
    if (isFull) return 'Full';
    if (isAlmostFull) {
      return spotsLeft == 1 ? '1 spot left' : '$spotsLeft spots left';
    }
    return 'Open';
  }

  SportActivity copyWith({
    String? title,
    int? sportId,
    String? location,
    DateTime? startsAt,
    int? maxPlayers,
    String? status,
    String? hostName,
    String? description,
    double? latitude,
    double? longitude,
    int? joinedCount,
    bool? isJoinedByMe,
  }) {
    return SportActivity(
      id: id,
      title: title ?? this.title,
      sportId: sportId ?? this.sportId,
      location: location ?? this.location,
      startsAt: startsAt ?? this.startsAt,
      maxPlayers: maxPlayers ?? this.maxPlayers,
      status: status ?? this.status,
      createdBy: createdBy,
      hostName: hostName ?? this.hostName,
      description: description ?? this.description,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      joinedCount: joinedCount ?? this.joinedCount,
      isJoinedByMe: isJoinedByMe ?? this.isJoinedByMe,
      createdAt: createdAt,
    );
  }

  factory SportActivity.fromJson(
    Map<String, dynamic> json, {
    int joinedCount = 0,
    bool isJoinedByMe = false,
    String hostName = 'Community Host',
  }) {
    return SportActivity(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] ?? '').toString(),
      sportId: (json['sport_id'] as num?)?.toInt() ?? 0,
      location: (json['location'] ?? '').toString(),
      startsAt:
          DateTime.tryParse((json['starts_at'] ?? '').toString())?.toLocal() ??
          DateTime.now().add(const Duration(days: 1)),
      maxPlayers: (json['max_players'] as num?)?.toInt() ?? 8,
      status: (json['status'] ?? 'open').toString(),
      createdBy: (json['created_by'] ?? '').toString(),
      hostName: (json['host_name'] as String?) ?? hostName,
      description: (json['description'] ?? '').toString(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      joinedCount: (json['joined_count'] as num?)?.toInt() ?? joinedCount,
      isJoinedByMe: json['is_joined_by_me'] as bool? ?? isJoinedByMe,
      createdAt: DateTime.tryParse((json['created_at'] ?? '').toString())
          ?.toLocal(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'sport_id': sportId,
    'location': location,
    'starts_at': startsAt.toUtc().toIso8601String(),
    'max_players': maxPlayers,
    'status': status,
    'created_by': createdBy,
    'host_name': hostName,
    'description': description,
    'latitude': latitude,
    'longitude': longitude,
    'joined_count': joinedCount,
    'is_joined_by_me': isJoinedByMe,
    'created_at': (createdAt ?? DateTime.now()).toUtc().toIso8601String(),
  };
}
