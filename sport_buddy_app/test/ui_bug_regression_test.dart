import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sport_buddy_app/data/demo_seed.dart';
import 'package:sport_buddy_app/data/sport_repository.dart';
import 'package:sport_buddy_app/models/models.dart';
import 'package:sport_buddy_app/providers/app_state.dart';
import 'package:sport_buddy_app/screens/explore/explore_tab.dart';
import 'package:sport_buddy_app/screens/home/activity_detail_sheet.dart';
import 'package:sport_buddy_app/screens/home/host_activity_sheet.dart';
import 'package:sport_buddy_app/screens/map/map_court_list_sheet.dart';
import 'package:sport_buddy_app/screens/map/map_tab.dart';
import 'package:sport_buddy_app/screens/user_shell.dart';
import 'package:sport_buddy_app/services/location_service.dart';
import 'package:sport_buddy_app/theme/sport_buddy_theme.dart';
import 'package:sport_buddy_app/widgets/phone_frame_wrapper.dart';

class _FakeRepo implements SportRepository {
  _FakeRepo({
    required this.user,
    required this.sports,
    required this.activities,
    required this.photos,
    this.venues = DemoSeed.venues,
    this.teammates = const [],
  });

  final AppUser user;
  final List<SportCategory> sports;
  final List<VenuePreset> venues;
  final List<SportActivity> activities;
  final List<ActivityPhoto> photos;
  final List<AppUser> teammates;

  @override
  bool get isLive => true;

  @override
  Stream<void> get onAuthSignedOut => const Stream.empty();

  @override
  Future<SportActivity> cancelActivity({
    required int activityId,
    required String userId,
  }) async {
    return activities
        .firstWhere((a) => a.id == activityId)
        .copyWith(status: 'cancelled');
  }

  @override
  Future<AppUser?> restoreSession() async => user;

  @override
  Future<List<SportCategory>> fetchSports() async => sports;

  @override
  Future<List<VenuePreset>> fetchVenues() async => venues;

  @override
  Future<List<SportActivity>> fetchActivities({required String? currentUserId}) async =>
      activities;

  @override
  Future<List<ActivityPhoto>> fetchPhotoFeed({required String? currentUserId}) async =>
      photos;

  @override
  Future<List<AppUser>> fetchTeammates({required String currentUserId}) async =>
      teammates;

  @override
  Future<List<ActivityComment>> fetchComments(int activityId) async => [];

  @override
  Future<ActivityComment> addComment({
    required int activityId,
    required AppUser author,
    required String body,
  }) => throw UnimplementedError();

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
  }) => throw UnimplementedError();

  @override
  Future<void> joinActivity({required int activityId, required String userId}) async {}

  @override
  Future<void> leaveActivity({required int activityId, required String userId}) async {}

  @override
  Future<AppUser> register({
    required String fullName,
    required String email,
    required String password,
    required String location,
    required String skillLevel,
    required List<int> favouriteSportIds,
  }) => throw UnimplementedError();

  @override
  Future<void> resetDemoData() async {}

  @override
  Future<AppUser> signIn({required String email, required String password}) async => user;

  @override
  Future<void> signOut() async {}

  @override
  Future<ActivityPhoto> submitPhoto({
    required AppUser uploader,
    required int activityId,
    required String activityTitle,
    required int sportId,
    required String caption,
    required Uint8List bytes,
    required String fileName,
  }) => throw UnimplementedError();

  @override
  Future<AppUser> updateProfile(AppUser user) async => user;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('ExploreTab Photo Feed shows published photos without moderation badges', (tester) async {
    final user = const AppUser(id: 'u-1', fullName: 'Aiman Hakim');
    final repo = _FakeRepo(
      user: user,
      sports: DemoSeed.sports,
      activities: const [],
      photos: [
        ActivityPhoto(
          id: 99,
          userId: 'u-1',
          uploaderName: 'Aiman Hakim',
          activityId: 1,
          activityTitle: 'Night Badminton',
          sportId: 4,
          caption: 'Published shot',
          status: 'approved',
          createdAt: DateTime(2026, 12, 24),
        ),
        ActivityPhoto(
          id: 100,
          userId: 'u-1',
          uploaderName: 'Aiman Hakim',
          activityId: 1,
          activityTitle: 'Hidden Pending',
          sportId: 4,
          caption: 'Should not appear',
          status: 'pending',
          createdAt: DateTime(2026, 12, 24),
        ),
      ],
    );
    final state = AppState(repo);
    await state.initialize();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: MaterialApp(
          theme: SportBuddyTheme.light,
          home: const Scaffold(body: ExploreTab()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Photo Feed'));
    await tester.pumpAndSettle();

    expect(find.text('Published shot'), findsOneWidget);
    expect(find.text('Should not appear'), findsNothing);
    expect(find.text('Pending Moderation'), findsNothing);
    expect(find.text('Approved'), findsNothing);
    expect(find.text('Rejected'), findsNothing);
  });

  testWidgets('ActivityDetailSheet does not duplicate You badge for host in live mode', (tester) async {
    final user = const AppUser(id: 'u-host', fullName: 'Aiman Hakim');
    final repo = _FakeRepo(
      user: user,
      sports: DemoSeed.sports,
      activities: [
        SportActivity(
          id: 1,
          title: 'Host Game',
          sportId: 1,
          location: 'Shah Alam',
          startsAt: DateTime.now().add(const Duration(days: 2)),
          maxPlayers: 8,
          status: 'open',
          createdBy: 'u-host',
          hostName: 'You',
          joinedCount: 1,
          isJoinedByMe: true,
        ),
      ],
      photos: const [],
    );
    final state = AppState(repo);
    await state.initialize();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: MaterialApp(
          theme: SportBuddyTheme.light,
          home: const Scaffold(body: ActivityDetailSheet(activityId: 1)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('You (Host)'), findsOneWidget);
    expect(find.text('You'), findsNothing);
    expect(find.text("You're hosting this game"), findsOneWidget);
    expect(find.text('Cancel Activity'), findsOneWidget);
    expect(find.text('Leave Activity'), findsNothing);
  });

  testWidgets('PhoneFrameWrapper does not overflow on short desktop viewport', (tester) async {
    tester.view.physicalSize = const Size(800, 480);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: SportBuddyTheme.light,
        home: const PhoneFrameWrapper(
          child: Scaffold(body: Center(child: Text('Ok'))),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Ok'), findsOneWidget);
  });

  testWidgets('MapTab defaults to Courts and switches cleanly to Games', (tester) async {
    final user = const AppUser(id: 'u-1', fullName: 'Aiman Hakim');
    final repo = _FakeRepo(
      user: user,
      sports: DemoSeed.sports,
      venues: const [
        VenuePreset(
          id: 1,
          sportId: 4,
          name: 'Stadium Hang Jebat',
          city: 'Melaka',
          region: 'Melaka',
          latitude: 2.2886,
          longitude: 102.2330,
        ),
      ],
      activities: [
        SportActivity(
          id: 1,
          title: 'KLCC Run',
          sportId: 6,
          location: 'KLCC Park Running Track',
          startsAt: DateTime.now().add(const Duration(days: 2)),
          maxPlayers: 10,
          status: 'open',
          createdBy: 'u-1',
          latitude: 3.1556,
          longitude: 101.7155,
          joinedCount: 1,
        ),
      ],
      photos: const [],
    );
    final state = AppState(repo);
    await state.initialize();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: MaterialApp(
          theme: SportBuddyTheme.light,
          home: Scaffold(
            body: MapTab(
              autoLocate: false,
              locationFetcher: ({bool requestPermission = true}) async =>
                  const LocationResult(position: LatLng(2.2900, 102.2330)),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('1 court'), findsOneWidget);
    expect(find.text('Stadium Hang Jebat'), findsOneWidget);
    expect(find.text('Host Here'), findsOneWidget);
    expect(find.text('OSM Preview'), findsOneWidget);

    await tester.tap(find.text('Games'));
    await tester.pump();

    expect(find.text('1 venue'), findsOneWidget);
    expect(find.text('1 venues'), findsNothing);
    expect(find.text('KLCC Run'), findsOneWidget);
  });

  testWidgets('MapCourtListSheet sorts nearest court first when location is set', (tester) async {
    tester.view.physicalSize = const Size(430, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final user = const AppUser(id: 'u-1', fullName: 'Aiman Hakim');
    const farCourt = VenuePreset(
      id: 1,
      sportId: 4,
      name: 'Far Court',
      city: 'KL',
      region: 'Klang Valley',
      latitude: 3.2000,
      longitude: 101.7000,
    );
    const nearCourt = VenuePreset(
      id: 2,
      sportId: 4,
      name: 'Near Court',
      city: 'Melaka',
      region: 'Melaka',
      latitude: 2.2900,
      longitude: 102.2330,
    );
    const unpinnedCourt = VenuePreset(
      id: 3,
      sportId: 4,
      name: 'Unpinned Court',
      city: 'PJ',
      region: 'Klang Valley',
    );
    final repo = _FakeRepo(
      user: user,
      sports: DemoSeed.sports,
      venues: const [farCourt, nearCourt, unpinnedCourt],
      activities: const [],
      photos: const [],
    );
    final state = AppState(repo);
    await state.initialize();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: MaterialApp(
          theme: SportBuddyTheme.light,
          home: Scaffold(
            body: MapCourtListSheet(
              regionLabel: 'All Malaysia',
              venues: const [farCourt, unpinnedCourt, nearCourt],
              initialUserLocation: const LatLng(2.2905, 102.2330),
              onRequestLocation: () async => null,
              onSelectOnMap: (_) {},
              onHostHere: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final nearY = tester.getTopLeft(find.text('Near Court')).dy;
    final farY = tester.getTopLeft(find.text('Far Court')).dy;
    final unpinnedY = tester.getTopLeft(find.text('Unpinned Court')).dy;
    expect(nearY, lessThan(farY));
    expect(farY, lessThan(unpinnedY));
    expect(find.text('Unpinned'), findsOneWidget);
  });

  testWidgets('HostActivitySheet pre-fills venue name when initialVenue is passed', (tester) async {
    final user = const AppUser(id: 'u-1', fullName: 'Aiman Hakim');
    const court = VenuePreset(
      id: 5,
      sportId: 4,
      name: 'Pro One Badminton Centre',
      city: 'Wangsa Maju',
      region: 'Klang Valley',
      latitude: 3.20052,
      longitude: 101.72547,
    );
    final repo = _FakeRepo(
      user: user,
      sports: DemoSeed.sports,
      venues: const [court],
      activities: const [],
      photos: const [],
    );
    final state = AppState(repo);
    await state.initialize();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: MaterialApp(
          theme: SportBuddyTheme.light,
          home: const Scaffold(body: HostActivitySheet(initialVenue: court)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pro One Badminton Centre'), findsWidgets);
  });

  testWidgets('UserShell shows 4 tabs without Chats', (tester) async {
    final user = const AppUser(id: 'u-1', fullName: 'Aiman Hakim');
    final repo = _FakeRepo(
      user: user,
      sports: DemoSeed.sports,
      activities: const [],
      photos: const [],
    );
    final state = AppState(repo);
    await state.initialize();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: MaterialApp(
          theme: SportBuddyTheme.light,
          home: const UserShell(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Map'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Chats'), findsNothing);
  });

  testWidgets('ExploreTab teammate cards do not render Message button', (tester) async {
    final user = const AppUser(id: 'u-1', fullName: 'Aiman Hakim');
    final repo = _FakeRepo(
      user: user,
      sports: DemoSeed.sports,
      activities: const [],
      photos: const [],
      teammates: const [
        AppUser(
          id: 'u-2',
          fullName: 'Nurul Aina',
          skillLevel: 'Intermediate',
          location: 'Shah Alam',
          favouriteSportIds: [4],
        ),
      ],
    );
    final state = AppState(repo);
    await state.initialize();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: MaterialApp(
          theme: SportBuddyTheme.light,
          home: const Scaffold(body: ExploreTab()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nurul Aina'), findsOneWidget);
    expect(find.text('Message'), findsNothing);
  });
}
