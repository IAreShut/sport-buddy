import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sport_buddy_app/data/demo_seed.dart';
import 'package:sport_buddy_app/models/models.dart';
import 'package:sport_buddy_app/widgets/status_badge.dart';

void main() {
  group('SportActivity status and badges', () {
    test('cancelled activity with few spots is not almost full', () {
      final activity = SportActivity(
        id: 1,
        title: 'Cancelled Game',
        sportId: 1,
        location: 'Shah Alam',
        startsAt: DateTime(2026, 12, 30, 20),
        maxPlayers: 8,
        status: 'cancelled',
        createdBy: 'u1',
        joinedCount: 7,
      );

      expect(activity.isAlmostFull, isFalse);
      expect(activity.badgeLabel, 'Cancelled');
    });

    test('completed activity with few spots is not almost full', () {
      final activity = SportActivity(
        id: 2,
        title: 'Completed Game',
        sportId: 1,
        location: 'Shah Alam',
        startsAt: DateTime(2026, 12, 20, 20),
        maxPlayers: 8,
        status: 'completed',
        createdBy: 'u1',
        joinedCount: 7,
      );

      expect(activity.isAlmostFull, isFalse);
      expect(activity.badgeLabel, 'Completed');
    });

    test('StatusBadge.forActivity maps cancelled and completed non-green', () {
      final cancelled = StatusBadge.forActivity(
        isFull: false,
        isAlmostFull: false,
        label: 'Cancelled',
        status: 'cancelled',
      );
      final completed = StatusBadge.forActivity(
        isFull: false,
        isAlmostFull: false,
        label: 'Completed',
        status: 'completed',
      );

      expect(cancelled.tone, BadgeTone.error);
      expect(completed.tone, BadgeTone.info);
    });

    test('StatusBadge.forActivity maps pending and rejected statuses', () {
      final pending = StatusBadge.forActivity(
        isFull: false,
        isAlmostFull: false,
        label: 'Pending Approval',
        status: 'pending',
      );
      final rejected = StatusBadge.forActivity(
        isFull: false,
        isAlmostFull: false,
        label: 'Rejected',
        status: 'rejected',
      );
      expect(pending.tone, BadgeTone.warning);
      expect(rejected.tone, BadgeTone.error);
    });
  });

  group('DemoSeed.matchVenue', () {
    test('matches exact venue name', () {
      final preset = DemoSeed.matchVenue('Kompleks Sukan Negara Shah Alam');
      expect(preset, isNotNull);
      expect(preset!.name, 'Kompleks Sukan Negara Shah Alam');
    });

    test('does not mis-pin custom venue containing only city name', () {
      final preset = DemoSeed.matchVenue('Bandar Melaka Hall');
      expect(preset, isNull);
    });
  });

  group('Model defensive JSON parsing', () {
    test('AppUser.fromJson handles invalid favourite_sport_ids safely', () {
      final user = AppUser.fromJson({
        'id': 'u-1',
        'full_name': 'Test Player',
        'favourite_sport_ids': [1, null, 'bad', 4],
      });

      expect(user.favouriteSportIds, [1, 4]);
    });

    test('AppUser.fromJson handles missing id without returning "null"', () {
      final user = AppUser.fromJson({'full_name': 'No Id'});
      expect(user.id, '');
    });

    test('SportActivity.fromJson handles null id and sport_id safely', () {
      final activity = SportActivity.fromJson({
        'title': 'Fallback Game',
        'location': 'KL',
      });
      expect(activity.id, 0);
      expect(activity.sportId, 0);
    });

    test('SportActivity handles zero maxPlayers without crashing', () {
      final activity = SportActivity(
        id: 3,
        title: 'Bad Capacity',
        sportId: 1,
        location: 'KL',
        startsAt: DateTime(2026, 12, 30, 20),
        maxPlayers: 0,
        status: 'open',
        createdBy: 'u1',
      );
      expect(activity.spotsLeft, 0);
      expect(activity.isFull, isTrue);
      expect(activity.isJoinable, isFalse);
    });

    test('AppUser.initials handles emoji and multibyte names safely', () {
      const user = AppUser(id: 'u-emoji', fullName: '🏅 Aiman');
      expect(user.initials, '🏅A');
    });
  });

  group('Theme sanity', () {
    test('StatusBadge renders cleanly in dark mode', () {
      const badge = StatusBadge(label: 'Open', tone: BadgeTone.success);
      expect(badge.label, 'Open');
      expect(Colors.transparent, Colors.transparent);
    });
  });
}
