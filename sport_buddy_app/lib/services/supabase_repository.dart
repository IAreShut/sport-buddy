import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';
import '../data/demo_seed.dart';
import '../data/sport_repository.dart';
import '../models/models.dart';

class SupabaseRepository implements SportRepository {
  SupabaseRepository(this._client);

  final SupabaseClient _client;

  @override
  bool get isLive => true;

  @override
  Stream<void> get onAuthSignedOut => _client.auth.onAuthStateChange
      .where((state) => state.event == AuthChangeEvent.signedOut)
      .map((_) {});

  bool _isMissingRpcError(Object error) {
    if (error is PostgrestException) {
      return error.code == '42883' || error.code == 'PGRST202';
    }
    return false;
  }

  bool _isMissingColumnError(Object error) {
    if (error is PostgrestException) {
      return error.code == '42703' || error.code == 'PGRST204';
    }
    return false;
  }

  @override
  Future<AppUser?> restoreSession() async {
    final session = _client.auth.currentSession;
    if (session == null) return null;
    final profile = await _fetchProfile(
      session.user.id,
      fallbackEmail: session.user.email,
    );
    if (profile.isSuspended) {
      await _client.auth.signOut();
      return null;
    }
    return profile;
  }

  Future<AppUser> _fetchProfile(String userId, {String? fallbackEmail}) async {
    final row = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();
    if (row == null) {
      throw Exception(
        'Your player profile could not be loaded. Please sign in again.',
      );
    }
    final user = AppUser.fromJson(row);
    if (user.email.isEmpty && fallbackEmail != null) {
      return user.copyWith(email: fallbackEmail);
    }
    return user;
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    final user = response.user;
    if (user == null) {
      throw Exception('Sign in failed. Please check your credentials.');
    }
    final profile = await _fetchProfile(user.id, fallbackEmail: user.email);
    if (profile.isSuspended) {
      await _client.auth.signOut();
      throw Exception('Your account is currently suspended. Contact an admin.');
    }
    return profile;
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
    final normalizedEmail = email.trim();
    final response = await _client.auth.signUp(
      email: normalizedEmail,
      password: password,
      data: {
        'full_name': fullName.trim(),
        'location': location.trim(),
        'skill_level': skillLevel,
        'favourite_sport_ids': favouriteSportIds,
      },
    );
    final user = response.user;
    if (user == null) {
      throw Exception('Registration failed. Please try again.');
    }
    if (user.identities != null && user.identities!.isEmpty) {
      throw Exception(
        'An account with this email already exists. Try signing in instead.',
      );
    }

    final initial = AppUser(
      id: user.id,
      fullName: fullName.trim(),
      email: normalizedEmail,
      location: location.trim(),
      skillLevel: skillLevel,
      favouriteSportIds: favouriteSportIds,
    );

    if (response.session == null) {
      throw EmailConfirmationRequiredException(normalizedEmail);
    }

    try {
      return await updateProfile(initial);
    } catch (_) {
      return _fetchProfile(user.id, fallbackEmail: normalizedEmail);
    }
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  @override
  Future<List<SportCategory>> fetchSports() async {
    final rows = await _client
        .from('sports_categories')
        .select('id, name, slug, is_active')
        .eq('is_active', true)
        .order('id');
    return (rows as List<dynamic>)
        .map((r) => SportCategory.fromJson(Map<String, dynamic>.from(r as Map)))
        .toList();
  }

  @override
  Future<List<SportActivity>> fetchActivities({
    required String? currentUserId,
  }) async {
    List<dynamic> rows;
    try {
      rows = await _client
          .from('activities')
          .select(
            'id, title, sport_id, location, starts_at, max_players, status, created_by, created_at, description, latitude, longitude',
          )
          .inFilter('status', ['open', 'full'])
          .order('starts_at', ascending: true);
    } catch (e) {
      if (!_isMissingColumnError(e)) rethrow;
      rows = await _client
          .from('activities')
          .select(
            'id, title, sport_id, location, starts_at, max_players, status, created_by, created_at',
          )
          .inFilter('status', ['open', 'full'])
          .order('starts_at', ascending: true);
    }

    final counts = <int, int>{};
    try {
      final countRows = await _client.rpc('get_activity_signup_counts');
      for (final raw in countRows as List<dynamic>) {
        final map = Map<String, dynamic>.from(raw as Map);
        counts[(map['activity_id'] as num).toInt()] =
            (map['joined_count'] as num).toInt();
      }
    } catch (e) {
      if (!_isMissingRpcError(e)) rethrow;
    }

    final joinedIds = <int>{};
    if (currentUserId != null) {
      final mySignups = await _client
          .from('activity_signups')
          .select('activity_id')
          .eq('user_id', currentUserId)
          .eq('status', 'joined');
      for (final raw in mySignups as List<dynamic>) {
        joinedIds.add(((raw as Map)['activity_id'] as num).toInt());
      }
    }

    return rows.map((raw) {
      final map = Map<String, dynamic>.from(raw as Map);
      final id = (map['id'] as num).toInt();
      final preset = DemoSeed.matchVenue((map['location'] ?? '').toString());
      return SportActivity.fromJson(
        map,
        joinedCount: counts[id] ?? 0,
        isJoinedByMe: joinedIds.contains(id),
        hostName: map['created_by'] == currentUserId
            ? 'You'
            : 'Community Host',
      ).copyWith(
        latitude: (map['latitude'] as num?)?.toDouble() ?? preset?.latitude,
        longitude: (map['longitude'] as num?)?.toDouble() ?? preset?.longitude,
      );
    }).toList();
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
    final preset = DemoSeed.matchVenue(location);
    final payload = <String, dynamic>{
      'title': title.trim(),
      'sport_id': sportId,
      'location': location.trim(),
      'starts_at': startsAt.toUtc().toIso8601String(),
      'max_players': maxPlayers,
      'status': 'open',
      'created_by': host.id,
      'description': description.trim(),
      'latitude': latitude ?? preset?.latitude,
      'longitude': longitude ?? preset?.longitude,
    };

    final inserted = await _client
        .from('activities')
        .insert(payload)
        .select()
        .single();

    final activity = SportActivity.fromJson(
      Map<String, dynamic>.from(inserted),
      hostName: host.fullName,
    );

    try {
      await joinActivity(activityId: activity.id, userId: host.id);
      return activity.copyWith(joinedCount: 1, isJoinedByMe: true);
    } catch (_) {
      return activity;
    }
  }

  @override
  Future<void> joinActivity({
    required int activityId,
    required String userId,
  }) async {
    await _client.from('activity_signups').upsert({
      'activity_id': activityId,
      'user_id': userId,
      'status': 'joined',
    }, onConflict: 'activity_id,user_id');
  }

  @override
  Future<void> leaveActivity({
    required int activityId,
    required String userId,
  }) async {
    final row = await _client
        .from('activity_signups')
        .update({'status': 'cancelled'})
        .eq('activity_id', activityId)
        .eq('user_id', userId)
        .select('activity_id')
        .maybeSingle();
    if (row == null) {
      throw Exception('Could not leave activity. Signup record was not updated.');
    }
  }

  @override
  Future<SportActivity> cancelActivity({
    required int activityId,
    required String userId,
  }) async {
    final row = await _client
        .from('activities')
        .update({'status': 'cancelled'})
        .eq('id', activityId)
        .eq('created_by', userId)
        .select()
        .maybeSingle();
    if (row == null) {
      throw Exception('Only the host can cancel this activity.');
    }
    return SportActivity.fromJson(Map<String, dynamic>.from(row));
  }

  @override
  Future<AppUser> updateProfile(AppUser user) async {
    final row = await _client
        .from('profiles')
        .update({
          'full_name': user.fullName.trim(),
          'location': user.location.trim(),
          'skill_level': user.skillLevel,
          'availability': user.availability.trim(),
          'favourite_sport_ids': user.favouriteSportIds,
          'bio': user.bio.trim(),
          'is_discoverable': user.isDiscoverable,
        })
        .eq('id', user.id)
        .select()
        .maybeSingle();
    if (row == null) {
      throw Exception('Profile update was blocked or not saved.');
    }
    return AppUser.fromJson(row);
  }

  @override
  Future<List<AppUser>> fetchTeammates({required String currentUserId}) async {
    try {
      final rows = await _client.rpc('get_teammate_directory');
      return (rows as List<dynamic>)
          .map((r) => AppUser.fromJson(Map<String, dynamic>.from(r as Map)))
          .where((u) => u.id != currentUserId)
          .toList();
    } catch (e) {
      if (_isMissingRpcError(e)) return [];
      rethrow;
    }
  }

  @override
  Future<List<ActivityComment>> fetchComments(int activityId) async {
    try {
      final rows = await _client.rpc(
        'get_activity_comments',
        params: {'p_activity_id': activityId},
      );
      return (rows as List<dynamic>)
          .map(
            (r) =>
                ActivityComment.fromJson(Map<String, dynamic>.from(r as Map)),
          )
          .toList();
    } catch (e) {
      if (_isMissingRpcError(e)) return [];
      rethrow;
    }
  }

  @override
  Future<ActivityComment> addComment({
    required int activityId,
    required AppUser author,
    required String body,
  }) async {
    final row = await _client
        .from('activity_comments')
        .insert({
          'activity_id': activityId,
          'user_id': author.id,
          'body': body.trim(),
        })
        .select()
        .single();
    return ActivityComment.fromJson({
      ...Map<String, dynamic>.from(row),
      'author_name': author.fullName,
    });
  }

  Future<String?> _signPhotoPath(String? path) async {
    if (path == null || path.trim().isEmpty) return null;
    try {
      return await _client.storage
          .from(AppConfig.photoBucket)
          .createSignedUrl(path, 3600);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<ActivityPhoto>> fetchPhotoFeed({
    required String? currentUserId,
  }) async {
    List<dynamic> rows;
    try {
      rows = await _client.rpc('get_photo_feed') as List<dynamic>;
    } catch (e) {
      if (!_isMissingRpcError(e)) rethrow;
      if (currentUserId == null) return [];
      rows = await _client
          .from('photo_submissions')
          .select()
          .or('status.eq.approved,user_id.eq.$currentUserId')
          .order('created_at', ascending: false) as List<dynamic>;
    }

    final photos = <ActivityPhoto>[];
    for (final raw in rows) {
      final sanitized = Map<String, dynamic>.from(raw as Map)
        ..['image_url'] = null;
      final photo = ActivityPhoto.fromJson(sanitized);
      final signedUrl = await _signPhotoPath(photo.imagePath);
      photos.add(
        signedUrl != null ? photo.copyWith(imageUrl: signedUrl) : photo,
      );
    }
    return photos;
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
    const maxBytes = 5 * 1024 * 1024;
    if (bytes.length > maxBytes) {
      throw Exception('Photo is too large. Please pick an image under 5 MB.');
    }
    final lowerName = fileName.trim().toLowerCase();
    final isAllowed = lowerName.endsWith('.jpg') ||
        lowerName.endsWith('.jpeg') ||
        lowerName.endsWith('.png') ||
        lowerName.endsWith('.webp');
    if (!isAllowed) {
      throw Exception('Only JPG, PNG, or WEBP images are allowed.');
    }

    final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final path =
        '${uploader.id}/${DateTime.now().millisecondsSinceEpoch}_$safeName';

    await _client.storage
        .from(AppConfig.photoBucket)
        .uploadBinary(path, bytes, fileOptions: const FileOptions(upsert: true));

    Map<String, dynamic> row;
    try {
      row = await _client
          .from('photo_submissions')
          .insert({
            'user_id': uploader.id,
            'activity_id': activityId,
            'caption': caption.trim(),
            'image_path': path,
            'image_url': null,
            'status': 'pending',
            'reviewed_by': null,
          })
          .select()
          .single();
    } catch (_) {
      try {
        await _client.storage.from(AppConfig.photoBucket).remove([path]);
      } catch (_) {
        // Best-effort cleanup of orphaned storage blob.
      }
      rethrow;
    }

    final signedUrl = await _signPhotoPath(path);

    return ActivityPhoto.fromJson({
      ...Map<String, dynamic>.from(row),
      'image_url': null,
      'uploader_name': uploader.fullName,
      'activity_title': activityTitle,
      'sport_id': sportId,
    }).copyWith(imagePath: path, imageUrl: signedUrl, memoryBytes: bytes);
  }

  @override
  Future<List<CommunityMessage>> fetchMessages(String threadKey) async {
    try {
      final rows = await _client.rpc(
        'get_community_messages',
        params: {'p_thread_key': threadKey},
      );
      return (rows as List<dynamic>)
          .map(
            (raw) => CommunityMessage.fromJson(
              Map<String, dynamic>.from(raw as Map),
            ),
          )
          .toList();
    } catch (e) {
      if (!_isMissingRpcError(e)) rethrow;
      // Fallback if get_community_messages RPC has not been deployed yet.
      final rows = await _client
          .from('community_messages')
          .select()
          .eq('thread_key', threadKey)
          .order('created_at', ascending: true);
      final currentId = _client.auth.currentUser?.id;
      return (rows as List<dynamic>).map((raw) {
        final map = Map<String, dynamic>.from(raw as Map);
        final isMine = map['sender_id'] == currentId;
        return CommunityMessage.fromJson(
          map,
          senderName: isMine ? 'You' : 'Teammate',
        );
      }).toList();
    }
  }

  @override
  Future<CommunityMessage> sendMessage({
    required String threadKey,
    required AppUser sender,
    required String body,
  }) async {
    final row = await _client
        .from('community_messages')
        .insert({
          'thread_key': threadKey,
          'sender_id': sender.id,
          'body': body.trim(),
        })
        .select()
        .single();
    return CommunityMessage.fromJson(
      Map<String, dynamic>.from(row),
      senderName: sender.fullName,
    );
  }

  @override
  Future<void> resetDemoData() async {
    // No-op for live Supabase database.
  }
}
