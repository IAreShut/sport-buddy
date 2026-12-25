import 'dart:typed_data';

class ActivityComment {
  const ActivityComment({
    required this.id,
    required this.activityId,
    required this.userId,
    required this.authorName,
    required this.body,
    required this.createdAt,
  });

  final int id;
  final int activityId;
  final String userId;
  final String authorName;
  final String body;
  final DateTime createdAt;

  factory ActivityComment.fromJson(Map<String, dynamic> json) {
    return ActivityComment(
      id: (json['id'] as num).toInt(),
      activityId: (json['activity_id'] as num).toInt(),
      userId: (json['user_id'] ?? '').toString(),
      authorName: (json['author_name'] ?? 'Sport Buddy Player').toString(),
      body: (json['body'] ?? '').toString(),
      createdAt:
          DateTime.tryParse((json['created_at'] ?? '').toString())?.toLocal() ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'activity_id': activityId,
    'user_id': userId,
    'author_name': authorName,
    'body': body,
    'created_at': createdAt.toUtc().toIso8601String(),
  };
}

class ActivityPhoto {
  const ActivityPhoto({
    required this.id,
    required this.userId,
    required this.uploaderName,
    required this.caption,
    required this.status,
    required this.createdAt,
    this.activityId,
    this.activityTitle,
    this.sportId,
    this.imagePath,
    this.imageUrl,
    this.memoryBytes,
    this.isSessionOnly = false,
  });

  final int id;
  final String userId;
  final String uploaderName;
  final int? activityId;
  final String? activityTitle;
  final int? sportId;
  final String caption;
  final String status;
  final DateTime createdAt;
  final String? imagePath;
  final String? imageUrl;
  final Uint8List? memoryBytes;
  final bool isSessionOnly;

  bool get isPending => status.toLowerCase() == 'pending';
  bool get isApproved => status.toLowerCase() == 'approved';
  bool get isRejected => status.toLowerCase() == 'rejected';

  ActivityPhoto copyWith({
    String? status,
    String? imagePath,
    Uint8List? memoryBytes,
    String? imageUrl,
    bool? isSessionOnly,
  }) {
    return ActivityPhoto(
      id: id,
      userId: userId,
      uploaderName: uploaderName,
      activityId: activityId,
      activityTitle: activityTitle,
      sportId: sportId,
      caption: caption,
      status: status ?? this.status,
      createdAt: createdAt,
      imagePath: imagePath ?? this.imagePath,
      imageUrl: imageUrl ?? this.imageUrl,
      memoryBytes: memoryBytes ?? this.memoryBytes,
      isSessionOnly: isSessionOnly ?? this.isSessionOnly,
    );
  }

  factory ActivityPhoto.fromJson(Map<String, dynamic> json) {
    return ActivityPhoto(
      id: (json['id'] as num).toInt(),
      userId: (json['user_id'] ?? '').toString(),
      uploaderName: (json['uploader_name'] ?? 'Sport Buddy Player').toString(),
      activityId: (json['activity_id'] as num?)?.toInt(),
      activityTitle: json['activity_title'] as String?,
      sportId: (json['sport_id'] as num?)?.toInt(),
      caption: (json['caption'] ?? '').toString(),
      status: (json['status'] ?? 'pending').toString(),
      createdAt:
          DateTime.tryParse((json['created_at'] ?? '').toString())?.toLocal() ??
          DateTime.now(),
      imagePath: json['image_path'] as String?,
      imageUrl: json['image_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'uploader_name': uploaderName,
    'activity_id': activityId,
    'activity_title': activityTitle,
    'sport_id': sportId,
    'caption': caption,
    'status': status,
    'created_at': createdAt.toUtc().toIso8601String(),
    'image_path': imagePath,
    'image_url': imageUrl,
  };
}

class CommunityMessage {
  const CommunityMessage({
    required this.id,
    required this.threadKey,
    required this.senderId,
    required this.senderName,
    required this.body,
    required this.createdAt,
  });

  final int id;
  final String threadKey;
  final String senderId;
  final String senderName;
  final String body;
  final DateTime createdAt;

  factory CommunityMessage.fromJson(
    Map<String, dynamic> json, {
    String senderName = 'Sport Buddy Player',
  }) {
    return CommunityMessage(
      id: (json['id'] as num).toInt(),
      threadKey: (json['thread_key'] ?? '').toString(),
      senderId: (json['sender_id'] ?? '').toString(),
      senderName: (json['sender_name'] as String?) ?? senderName,
      body: (json['body'] ?? '').toString(),
      createdAt:
          DateTime.tryParse((json['created_at'] ?? '').toString())?.toLocal() ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'thread_key': threadKey,
    'sender_id': senderId,
    'sender_name': senderName,
    'body': body,
    'created_at': createdAt.toUtc().toIso8601String(),
  };
}

class ChatThreadSummary {
  const ChatThreadSummary({
    required this.threadKey,
    required this.title,
    required this.subtitle,
    required this.emoji,
    this.lastMessage,
    this.lastMessageAt,
    this.isDirect = false,
  });

  final String threadKey;
  final String title;
  final String subtitle;
  final String emoji;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final bool isDirect;
}

class VenuePreset {
  const VenuePreset({
    required this.name,
    required this.city,
    required this.region,
    required this.latitude,
    required this.longitude,
  });

  final String name;
  final String city;
  final String region;
  final double latitude;
  final double longitude;
}

String buildDirectThreadKey(String uidA, String uidB) {
  final ids = [uidA, uidB]..sort();
  return 'dm:${ids[0]}_${ids[1]}';
}
