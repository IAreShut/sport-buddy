import 'dart:typed_data';

import '../models/models.dart';

class EmailConfirmationRequiredException implements Exception {
  const EmailConfirmationRequiredException(this.email);

  final String email;

  @override
  String toString() =>
      'Account created! Please check $email to confirm your email before signing in.';
}

abstract class SportRepository {
  bool get isLive;

  Stream<void> get onAuthSignedOut;

  Future<AppUser?> restoreSession();

  Future<AppUser> signIn({required String email, required String password});

  Future<AppUser> register({
    required String fullName,
    required String email,
    required String password,
    required String location,
    required String skillLevel,
    required List<int> favouriteSportIds,
  });

  Future<void> signOut();

  Future<List<SportCategory>> fetchSports();

  Future<List<SportActivity>> fetchActivities({required String? currentUserId});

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
  });

  Future<void> joinActivity({
    required int activityId,
    required String userId,
  });

  Future<void> leaveActivity({
    required int activityId,
    required String userId,
  });

  Future<SportActivity> cancelActivity({
    required int activityId,
    required String userId,
  });

  Future<AppUser> updateProfile(AppUser user);

  Future<List<AppUser>> fetchTeammates({required String currentUserId});

  Future<List<ActivityComment>> fetchComments(int activityId);

  Future<ActivityComment> addComment({
    required int activityId,
    required AppUser author,
    required String body,
  });

  Future<List<ActivityPhoto>> fetchPhotoFeed({required String? currentUserId});

  Future<ActivityPhoto> submitPhoto({
    required AppUser uploader,
    required int activityId,
    required String activityTitle,
    required int sportId,
    required String caption,
    required Uint8List bytes,
    required String fileName,
  });

  Future<List<CommunityMessage>> fetchMessages(String threadKey);

  Future<CommunityMessage> sendMessage({
    required String threadKey,
    required AppUser sender,
    required String body,
  });

  Future<void> resetDemoData();
}
