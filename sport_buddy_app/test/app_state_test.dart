import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sport_buddy_app/data/demo_seed.dart';
import 'package:sport_buddy_app/providers/app_state.dart';
import 'package:sport_buddy_app/services/demo_repository.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('defaults to ThemeMode.system when no preference is saved', () async {
    final state = AppState(DemoRepository());
    await state.initialize();
    expect(state.themeMode, ThemeMode.system);
  });

  test('supports join, leave, and re-join cycle in demo mode', () async {
    final state = AppState(DemoRepository());
    await state.initialize();
    await state.signIn(
      email: DemoSeed.users().first.email,
      password: 'demo-password',
    );

    final target = state.activities.firstWhere((a) => !a.isJoinedByMe && !a.isFull);
    final initialCount = target.joinedCount;

    await state.toggleJoinActivity(target);
    final afterJoin = state.activities.firstWhere((a) => a.id == target.id);
    expect(afterJoin.isJoinedByMe, isTrue);
    expect(afterJoin.joinedCount, initialCount + 1);

    await state.toggleJoinActivity(afterJoin);
    final afterLeave = state.activities.firstWhere((a) => a.id == target.id);
    expect(afterLeave.isJoinedByMe, isFalse);
    expect(afterLeave.joinedCount, initialCount);

    await state.toggleJoinActivity(afterLeave);
    final afterRejoin = state.activities.firstWhere((a) => a.id == target.id);
    expect(afterRejoin.isJoinedByMe, isTrue);
    expect(afterRejoin.joinedCount, initialCount + 1);
  });

  test('resetDemoData cancels pending demo DM auto-reply timer', () async {
    final repo = DemoRepository();
    final state = AppState(repo);
    await state.initialize();
    await state.signIn(
      email: DemoSeed.users().first.email,
      password: 'demo-password',
    );

    final threadKey = 'dm:${state.currentUser!.id}_demo-user-nurul';
    await state.sendMessage(threadKey, 'Hello Nurul!');
    await state.resetDemoData();

    await Future<void>.delayed(const Duration(milliseconds: 950));
    expect(state.messagesFor(threadKey), isEmpty);
  });

  test('uploadPhoto publishes an approved photo directly to the feed', () async {
    final state = AppState(DemoRepository());
    await state.initialize();
    await state.signIn(
      email: DemoSeed.users().first.email,
      password: 'demo-password',
    );
    final activity = state.activities.first;

    final ok = await state.uploadPhoto(
      activityId: activity.id,
      activityTitle: activity.title,
      sportId: activity.sportId,
      caption: 'Great match',
      bytes: Uint8List.fromList([1, 2, 3]),
      fileName: 'match.jpg',
    );

    expect(ok, isTrue);
    expect(state.photos.first.isApproved, isTrue);
  });

  test('signOut clears all cached user data (H1)', () async {
    final state = AppState(DemoRepository());
    await state.initialize();
    await state.signIn(
      email: DemoSeed.users().first.email,
      password: DemoRepository.defaultDemoPassword,
    );
    expect(state.activities, isNotEmpty);
    expect(state.teammates, isNotEmpty);
    expect(state.photos, isNotEmpty);

    await state.signOut();
    expect(state.currentUser, isNull);
    expect(state.activities, isEmpty);
    expect(state.teammates, isEmpty);
    expect(state.photos, isEmpty);
    expect(state.messagesFor('community:general'), isEmpty);
  });

  test('chatThreads includes all sport crews and teammates (H5)', () async {
    final state = AppState(DemoRepository());
    await state.initialize();
    await state.signIn(
      email: DemoSeed.users().first.email,
      password: DemoRepository.defaultDemoPassword,
    );

    final threads = state.chatThreads;
    final sportThreads = threads.where((t) => t.threadKey.startsWith('sport:'));
    final dmThreads = threads.where((t) => t.isDirect);
    expect(sportThreads.length, state.sports.length);
    expect(dmThreads.length, state.teammates.length);
  });

  test('demo DM auto-reply uses real teammate id instead of bot id (M9)', () async {
    final state = AppState(DemoRepository());
    await state.initialize();
    await state.signIn(
      email: DemoSeed.users().first.email,
      password: DemoRepository.defaultDemoPassword,
    );
    final mate = state.teammates.firstWhere((u) => u.id == 'demo-user-nurul');
    final threadKey = 'dm:${state.currentUser!.id}_${mate.id}';
    await state.sendMessage(threadKey, 'On my way!');
    await Future<void>.delayed(const Duration(milliseconds: 950));
    final reply = state.messagesFor(threadKey).last;
    expect(reply.senderId, mate.id);
    expect(reply.senderName, mate.fullName);
  });
}
