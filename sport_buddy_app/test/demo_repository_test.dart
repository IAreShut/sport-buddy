import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sport_buddy_app/data/demo_seed.dart';
import 'package:sport_buddy_app/services/demo_repository.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('DemoRepository auth (C5)', () {
    test('rejects unknown email and wrong password on signIn', () async {
      final repo = DemoRepository();
      await expectLater(
        () => repo.signIn(email: 'nobody@example.com', password: 'demo-password'),
        throwsException,
      );
      await expectLater(
        () => repo.signIn(
          email: DemoSeed.users().first.email,
          password: 'wrong-password',
        ),
        throwsException,
      );
    });

    test('rejects duplicate email on register', () async {
      final repo = DemoRepository();
      await expectLater(
        () => repo.register(
          fullName: 'Duplicate Aiman',
          email: DemoSeed.users().first.email.toUpperCase(),
          password: 'password123',
          location: 'Shah Alam',
          skillLevel: 'Beginner',
          favouriteSportIds: const [1],
        ),
        throwsException,
      );
    });
  });

  group('DemoRepository activities and per-user signups (H3/M10)', () {
    test('custom venue leaves coordinates null instead of Shah Alam fallback', () async {
      final repo = DemoRepository();
      final user = await repo.signIn(
        email: DemoSeed.users().first.email,
        password: DemoRepository.defaultDemoPassword,
      );
      final created = await repo.createActivity(
        host: user,
        title: 'Penang Friendly Pickleball',
        sportId: 1,
        location: 'Dewan Komuniti Bayan Lepas, Penang',
        startsAt: DateTime.now().add(const Duration(days: 2)),
        maxPlayers: 8,
        description: 'Casual game',
      );
      expect(created.latitude, isNull);
      expect(created.longitude, isNull);
    });

    test('hosted activity starts pending at 0 players and is hidden from other users', () async {
      final repo = DemoRepository();
      final aiman = await repo.signIn(
        email: DemoSeed.users().first.email,
        password: DemoRepository.defaultDemoPassword,
      );
      final created = await repo.createActivity(
        host: aiman,
        title: 'Host Owned Game',
        sportId: 4,
        location: 'Kompleks Sukan Negara Shah Alam',
        startsAt: DateTime.now().add(const Duration(days: 2)),
        maxPlayers: 4,
        description: '',
      );

      expect(created.isPending, isTrue);
      expect(created.joinedCount, 0);
      expect(created.isJoinedByMe, isFalse);

      await expectLater(
        () => repo.leaveActivity(activityId: created.id, userId: aiman.id),
        throwsException,
      );

      final otherUser = await repo.register(
        fullName: 'Farah Lee',
        email: 'farah@uitm.edu.my',
        password: 'password123',
        location: 'Shah Alam',
        skillLevel: 'Intermediate',
        favouriteSportIds: const [4],
      );
      final farahView = await repo.fetchActivities(
        currentUserId: otherUser.id,
      );
      expect(farahView.any((a) => a.id == created.id), isFalse);

      await expectLater(
        () => repo.joinActivity(activityId: created.id, userId: otherUser.id),
        throwsException,
      );

      final cancelled = await repo.cancelActivity(
        activityId: created.id,
        userId: aiman.id,
      );
      expect(cancelled.status, 'cancelled');
    });
  });

  group('DemoRepository photo persistence (H9)', () {
    test('persists small photo bytes across repository reload', () async {
      final repo = DemoRepository();
      final user = await repo.signIn(
        email: DemoSeed.users().first.email,
        password: DemoRepository.defaultDemoPassword,
      );
      final bytes = Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10]);
      final submitted = await repo.submitPhoto(
        uploader: user,
        activityId: 101,
        activityTitle: 'Shah Alam Pickleball Social',
        sportId: 1,
        caption: 'Small PNG',
        bytes: bytes,
        fileName: 'small.png',
      );
      expect(submitted.isSessionOnly, isFalse);

      final reloadedRepo = DemoRepository();
      final feed = await reloadedRepo.fetchPhotoFeed(currentUserId: user.id);
      final loaded = feed.firstWhere((p) => p.id == submitted.id);
      expect(loaded.memoryBytes, bytes);
      expect(loaded.isSessionOnly, isFalse);
    });

    test('marks oversized demo photo as session-only', () async {
      final repo = DemoRepository();
      final user = await repo.signIn(
        email: DemoSeed.users().first.email,
        password: DemoRepository.defaultDemoPassword,
      );
      final bigBytes = Uint8List(DemoRepository.maxPersistedPhotoBytes + 1);
      final submitted = await repo.submitPhoto(
        uploader: user,
        activityId: 101,
        activityTitle: 'Shah Alam Pickleball Social',
        sportId: 1,
        caption: 'Big PNG',
        bytes: bigBytes,
        fileName: 'big.png',
      );
      expect(submitted.isSessionOnly, isTrue);

      final reloadedRepo = DemoRepository();
      final feed = await reloadedRepo.fetchPhotoFeed(currentUserId: user.id);
      final loaded = feed.firstWhere((p) => p.id == submitted.id);
      expect(loaded.memoryBytes, isNull);
    });
  });
}
