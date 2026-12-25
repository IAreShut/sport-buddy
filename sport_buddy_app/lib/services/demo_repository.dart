import 'dart:convert';
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/demo_seed.dart';
import '../data/sport_repository.dart';
import '../models/models.dart';

class DemoRepository implements SportRepository {
  static const String defaultDemoPassword = 'demo-password';
  static const int maxPersistedPhotoBytes = 200 * 1024;

  static const String _kCurrentUserId = 'sb_demo_current_user_id';
  static const String _kUsers = 'sb_demo_users';
  static const String _kPasswords = 'sb_demo_passwords';
  static const String _kActivities = 'sb_demo_activities';
  static const String _kSignups = 'sb_demo_signups';
  static const String _kComments = 'sb_demo_comments';
  static const String _kPhotos = 'sb_demo_photos';
  static const String _kPhotoBytes = 'sb_demo_photo_bytes';
  static const String _kMessages = 'sb_demo_messages';

  SharedPreferences? _prefs;
  final Map<int, Uint8List> _photoMemoryBytes = {};
  final Set<int> _sessionOnlyPhotoIds = {};

  List<AppUser> _users = [];
  Map<String, String> _passwords = {};
  List<SportActivity> _activities = [];
  Map<String, Set<String>> _signupsByActivity = {};
  List<ActivityComment> _comments = [];
  List<ActivityPhoto> _photos = [];
  Map<String, String> _persistedPhotoBase64 = {};
  List<CommunityMessage> _messages = [];
  bool _loaded = false;

  @override
  bool get isLive => false;

  @override
  Stream<void> get onAuthSignedOut => const Stream.empty();

  Future<void> _ensureLoaded() async {
    if (_loaded) return;
    _prefs = await SharedPreferences.getInstance();

    _users = _decodeList(
      _prefs?.getString(_kUsers),
      (json) => AppUser.fromJson(json),
      DemoSeed.users,
    );
    _passwords = _decodeStringMap(
      _prefs?.getString(_kPasswords),
      () => {
        for (final user in _users)
          user.email.toLowerCase(): defaultDemoPassword,
      },
    );
    _activities = _decodeList(
      _prefs?.getString(_kActivities),
      (json) => SportActivity.fromJson(json),
      DemoSeed.activities,
    );
    _signupsByActivity = _decodeSignupMap(_prefs?.getString(_kSignups));
    _comments = _decodeList(
      _prefs?.getString(_kComments),
      (json) => ActivityComment.fromJson(json),
      DemoSeed.comments,
    );
    _photos = _decodeList(
      _prefs?.getString(_kPhotos),
      (json) => ActivityPhoto.fromJson(json),
      DemoSeed.photos,
    );
    _persistedPhotoBase64 = _decodeStringMap(
      _prefs?.getString(_kPhotoBytes),
      () => {},
    );
    _messages = _decodeList(
      _prefs?.getString(_kMessages),
      (json) => CommunityMessage.fromJson(json),
      DemoSeed.messages,
    );
    _loaded = true;
  }

  List<T> _decodeList<T>(
    String? raw,
    T Function(Map<String, dynamic>) fromJson,
    List<T> Function() fallback,
  ) {
    if (raw == null || raw.isEmpty) return fallback();
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return fallback();
    }
  }

  Map<String, String> _decodeStringMap(
    String? raw,
    Map<String, String> Function() fallback,
  ) {
    if (raw == null || raw.isEmpty) return fallback();
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k, v.toString()));
    } catch (_) {
      return fallback();
    }
  }

  Map<String, Set<String>> _defaultSignups() {
    final map = <String, Set<String>>{};
    for (final a in _activities) {
      final key = '${a.id}';
      final members = <String>{};
      if (a.isJoinedByMe) {
        members.add(DemoSeed.demoUserId);
      }
      if (members.isNotEmpty) {
        map[key] = members;
      }
    }
    return map;
  }

  Map<String, Set<String>> _decodeSignupMap(String? raw) {
    if (raw == null || raw.isEmpty) return _defaultSignups();
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map(
        (k, v) => MapEntry(
          k,
          (v as List<dynamic>).map((e) => e.toString()).toSet(),
        ),
      );
    } catch (_) {
      return _defaultSignups();
    }
  }

  Future<void> _persist() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setString(
      _kUsers,
      jsonEncode(_users.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(_kPasswords, jsonEncode(_passwords));
    await prefs.setString(
      _kActivities,
      jsonEncode(_activities.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      _kSignups,
      jsonEncode(
        _signupsByActivity.map((k, v) => MapEntry(k, v.toList())),
      ),
    );
    await prefs.setString(
      _kComments,
      jsonEncode(_comments.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      _kPhotos,
      jsonEncode(_photos.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(_kPhotoBytes, jsonEncode(_persistedPhotoBase64));
    await prefs.setString(
      _kMessages,
      jsonEncode(_messages.map((e) => e.toJson()).toList()),
    );
  }

  @override
  Future<AppUser?> restoreSession() async {
    await _ensureLoaded();
    final savedId = _prefs?.getString(_kCurrentUserId);
    if (savedId == null || savedId.isEmpty) return null;
    for (final user in _users) {
      if (user.id == savedId) {
        if (user.isSuspended) {
          await _prefs?.remove(_kCurrentUserId);
          return null;
        }
        return user;
      }
    }
    return null;
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    await _ensureLoaded();
    final normalized = email.trim().toLowerCase();
    final matched = _users.where((u) => u.email.toLowerCase() == normalized);
    if (matched.isEmpty) {
      throw Exception('No demo account found for that email.');
    }
    final user = matched.first;
    final expectedPassword = _passwords[normalized] ?? defaultDemoPassword;
    if (password != expectedPassword) {
      throw Exception('Incorrect password. Please try again.');
    }
    if (user.isSuspended) {
      throw Exception('Your account is currently suspended. Contact an admin.');
    }
    await _prefs?.setString(_kCurrentUserId, user.id);
    return user;
  }

  @override
  Future<AppUser> register({
    required String fullName,
    required String email,
    required String password,
    required String location,
    required String skillLevel,
    required List<int> favouriteSportIds,
  }) async {
    await _ensureLoaded();
    final normalized = email.trim().toLowerCase();
    final exists = _users.any((u) => u.email.toLowerCase() == normalized);
    if (exists) {
      throw Exception('An account with this email already exists.');
    }
    final newUser = AppUser(
      id: 'demo-user-${DateTime.now().millisecondsSinceEpoch}',
      fullName: fullName.trim().isEmpty ? 'Sport Buddy Player' : fullName.trim(),
      email: normalized,
      location: location.trim().isEmpty ? 'Shah Alam, Selangor' : location.trim(),
      skillLevel: skillLevel,
      favouriteSportIds: favouriteSportIds,
    );
    _users = [..._users, newUser];
    _passwords = {..._passwords, normalized: password};
    await _prefs?.setString(_kCurrentUserId, newUser.id);
    await _persist();
    return newUser;
  }

  @override
  Future<void> signOut() async {
    await _ensureLoaded();
    await _prefs?.remove(_kCurrentUserId);
  }

  @override
  Future<List<SportCategory>> fetchSports() async {
    await _ensureLoaded();
    return List.of(DemoSeed.sports);
  }

  @override
  Future<List<SportActivity>> fetchActivities({
    required String? currentUserId,
  }) async {
    await _ensureLoaded();
    final resolved = _activities.map((a) {
      final joinedUsers = _signupsByActivity['${a.id}'] ?? const <String>{};
      final isMine = currentUserId != null && joinedUsers.contains(currentUserId);
      return a.copyWith(isJoinedByMe: isMine);
    }).toList()
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    return resolved;
  }

  @override
  Future<SportActivity> createActivity({
    required AppUser host,
    required String title,
    required int sportId,
    required String location,
    required DateTime startsAt,
    required int maxPlayers,
    required String description,
    double? latitude,
    double? longitude,
  }) async {
    await _ensureLoaded();
    final preset = DemoSeed.matchVenue(location);
    final nextId = _activities.isEmpty
        ? 101
        : _activities.map((a) => a.id).reduce((a, b) => a > b ? a : b) + 1;
    final created = SportActivity(
      id: nextId,
      title: title.trim(),
      sportId: sportId,
      location: location.trim(),
      startsAt: startsAt,
      maxPlayers: maxPlayers,
      status: 'open',
      createdBy: host.id,
      hostName: host.fullName,
      description: description.trim(),
      latitude: latitude ?? preset?.latitude,
      longitude: longitude ?? preset?.longitude,
      joinedCount: 1,
      isJoinedByMe: true,
      createdAt: DateTime.now(),
    );
    _activities = [created, ..._activities];
    _signupsByActivity = {
      ..._signupsByActivity,
      '${created.id}': {host.id},
    };
    await _persist();
    return created;
  }

  @override
  Future<void> joinActivity({
    required int activityId,
    required String userId,
  }) async {
    await _ensureLoaded();
    final index = _activities.indexWhere((a) => a.id == activityId);
    if (index == -1) {
      throw Exception('Activity not found.');
    }
    final target = _activities[index];
    if (target.status != 'open') {
      throw Exception('Activity is not open for joining.');
    }
    final key = '$activityId';
    final members = Set<String>.from(_signupsByActivity[key] ?? const <String>{});
    if (members.contains(userId)) return;
    if (target.isFull) {
      throw Exception('Activity is already full.');
    }
    members.add(userId);
    final nextCount = target.joinedCount + 1;
    _signupsByActivity = {..._signupsByActivity, key: members};
    _activities = _activities.map((a) {
      if (a.id != activityId) return a;
      return a.copyWith(
        joinedCount: nextCount,
        isJoinedByMe: true,
        status: nextCount >= a.maxPlayers ? 'full' : 'open',
      );
    }).toList();
    await _persist();
  }

  @override
  Future<void> leaveActivity({
    required int activityId,
    required String userId,
  }) async {
    await _ensureLoaded();
    final index = _activities.indexWhere((a) => a.id == activityId);
    if (index == -1) {
      throw Exception('Activity not found.');
    }
    final target = _activities[index];
    if (target.createdBy == userId) {
      throw Exception(
        'Hosts cannot leave their own game. Cancel the activity instead.',
      );
    }
    if (!target.isActive) {
      throw Exception('Cannot leave an inactive activity.');
    }
    final key = '$activityId';
    final members = Set<String>.from(_signupsByActivity[key] ?? const <String>{});
    if (!members.contains(userId)) return;
    members.remove(userId);
    final nextCount = (target.joinedCount - 1).clamp(0, target.maxPlayers);
    _signupsByActivity = {..._signupsByActivity, key: members};
    _activities = _activities.map((a) {
      if (a.id != activityId) return a;
      return a.copyWith(
        joinedCount: nextCount,
        isJoinedByMe: false,
        status: nextCount < a.maxPlayers ? 'open' : a.status,
      );
    }).toList();
    await _persist();
  }

  @override
  Future<SportActivity> cancelActivity({
    required int activityId,
    required String userId,
  }) async {
    await _ensureLoaded();
    final index = _activities.indexWhere((a) => a.id == activityId);
    if (index == -1) {
      throw Exception('Activity not found.');
    }
    final target = _activities[index];
    if (target.createdBy != userId) {
      throw Exception('Only the host can cancel this activity.');
    }
    final updated = target.copyWith(status: 'cancelled');
    _activities = _activities.map((a) => a.id == activityId ? updated : a).toList();
    await _persist();
    return updated;
  }

  @override
  Future<AppUser> updateProfile(AppUser user) async {
    await _ensureLoaded();
    _users = _users.map((u) => u.id == user.id ? user : u).toList();
    await _persist();
    return user;
  }

  @override
  Future<List<AppUser>> fetchTeammates({required String currentUserId}) async {
    await _ensureLoaded();
    return _users
        .where((u) => u.id != currentUserId && u.isDiscoverable && !u.isSuspended)
        .toList();
  }

  @override
  Future<List<ActivityComment>> fetchComments(int activityId) async {
    await _ensureLoaded();
    return _comments.where((c) => c.activityId == activityId).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  @override
  Future<ActivityComment> addComment({
    required int activityId,
    required AppUser author,
    required String body,
  }) async {
    await _ensureLoaded();
    final nextId = _comments.isEmpty
        ? 1
        : _comments.map((c) => c.id).reduce((a, b) => a > b ? a : b) + 1;
    final comment = ActivityComment(
      id: nextId,
      activityId: activityId,
      userId: author.id,
      authorName: author.fullName,
      body: body.trim(),
      createdAt: DateTime.now(),
    );
    _comments = [..._comments, comment];
    await _persist();
    return comment;
  }

  Uint8List? _resolvePhotoBytes(int photoId) {
    final inMemory = _photoMemoryBytes[photoId];
    if (inMemory != null) return inMemory;
    final encoded = _persistedPhotoBase64['$photoId'];
    if (encoded == null || encoded.isEmpty) return null;
    try {
      final decoded = base64Decode(encoded);
      _photoMemoryBytes[photoId] = decoded;
      return decoded;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<ActivityPhoto>> fetchPhotoFeed({
    required String? currentUserId,
  }) async {
    await _ensureLoaded();
    final visible = _photos
        .where(
          (p) => p.isApproved || (currentUserId != null && p.userId == currentUserId),
        )
        .map((p) {
          final bytes = _resolvePhotoBytes(p.id);
          return p.copyWith(
            memoryBytes: bytes,
            isSessionOnly: _sessionOnlyPhotoIds.contains(p.id),
          );
        })
        .toList();

    visible.sort((a, b) {
      final aOwnPending = a.isPending && a.userId == currentUserId;
      final bOwnPending = b.isPending && b.userId == currentUserId;
      if (aOwnPending != bOwnPending) return aOwnPending ? -1 : 1;
      return b.createdAt.compareTo(a.createdAt);
    });
    return visible;
  }

  @override
  Future<ActivityPhoto> submitPhoto({
    required AppUser uploader,
    required int activityId,
    required String activityTitle,
    required int sportId,
    required String caption,
    required Uint8List bytes,
    required String fileName,
  }) async {
    await _ensureLoaded();
    final nextId = _photos.isEmpty
        ? 1
        : _photos.map((p) => p.id).reduce((a, b) => a > b ? a : b) + 1;
    final canPersist = bytes.length <= maxPersistedPhotoBytes;
    if (canPersist) {
      _persistedPhotoBase64 = {
        ..._persistedPhotoBase64,
        '$nextId': base64Encode(bytes),
      };
    } else {
      _sessionOnlyPhotoIds.add(nextId);
    }
    _photoMemoryBytes[nextId] = bytes;

    final photo = ActivityPhoto(
      id: nextId,
      userId: uploader.id,
      uploaderName: uploader.fullName,
      activityId: activityId,
      activityTitle: activityTitle,
      sportId: sportId,
      caption: caption.trim(),
      status: 'pending',
      createdAt: DateTime.now(),
      memoryBytes: bytes,
      isSessionOnly: !canPersist,
    );
    _photos = [photo, ..._photos];
    await _persist();
    return photo;
  }

  @override
  Future<List<CommunityMessage>> fetchMessages(String threadKey) async {
    await _ensureLoaded();
    return _messages.where((m) => m.threadKey == threadKey).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  @override
  Future<CommunityMessage> sendMessage({
    required String threadKey,
    required AppUser sender,
    required String body,
  }) async {
    await _ensureLoaded();
    final nextId = _messages.isEmpty
        ? 1
        : _messages.map((m) => m.id).reduce((a, b) => a > b ? a : b) + 1;
    final message = CommunityMessage(
      id: nextId,
      threadKey: threadKey,
      senderId: sender.id,
      senderName: sender.fullName,
      body: body.trim(),
      createdAt: DateTime.now(),
    );
    _messages = [..._messages, message];
    await _persist();
    return message;
  }

  @override
  Future<void> resetDemoData() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.remove(_kCurrentUserId);
    await prefs.remove(_kUsers);
    await prefs.remove(_kPasswords);
    await prefs.remove(_kActivities);
    await prefs.remove(_kSignups);
    await prefs.remove(_kComments);
    await prefs.remove(_kPhotos);
    await prefs.remove(_kPhotoBytes);
    await prefs.remove(_kMessages);
    _photoMemoryBytes.clear();
    _sessionOnlyPhotoIds.clear();
    _persistedPhotoBase64.clear();
    _users = DemoSeed.users();
    _passwords = {
      for (final user in _users) user.email.toLowerCase(): defaultDemoPassword,
    };
    _activities = DemoSeed.activities();
    _signupsByActivity = _defaultSignups();
    _comments = DemoSeed.comments();
    _photos = DemoSeed.photos();
    _messages = DemoSeed.messages();
    await _persist();
  }
}
