import '../models/models.dart';

class DemoSeed {
  static const String demoUserId = 'demo-user-aiman';

  static const List<SportCategory> sports = [
    SportCategory(
      id: 1,
      name: 'Pickleball',
      slug: 'pickleball',
      icon: '🏓',
    ),
    SportCategory(
      id: 2,
      name: 'Padel',
      slug: 'padel',
      icon: '🎾',
    ),
    SportCategory(
      id: 3,
      name: 'Tennis',
      slug: 'tennis',
      icon: '🎾',
    ),
    SportCategory(
      id: 4,
      name: 'Badminton',
      slug: 'badminton',
      icon: '🏸',
    ),
    SportCategory(
      id: 5,
      name: 'Futsal',
      slug: 'futsal',
      icon: '⚽',
    ),
    SportCategory(
      id: 6,
      name: 'Running',
      slug: 'running',
      icon: '🏃',
    ),
  ];

  static const List<VenuePreset> venues = [
    VenuePreset(
      name: 'Kompleks Sukan Negara Shah Alam',
      city: 'Shah Alam',
      region: 'Klang Valley',
      latitude: 3.0827,
      longitude: 101.5504,
    ),
    VenuePreset(
      name: 'Arena Futsal Subang Jaya',
      city: 'Subang Jaya',
      region: 'Klang Valley',
      latitude: 3.0650,
      longitude: 101.5900,
    ),
    VenuePreset(
      name: 'Padel Hub Bangi',
      city: 'Bangi',
      region: 'Klang Valley',
      latitude: 2.9420,
      longitude: 101.7750,
    ),
    VenuePreset(
      name: 'KLCC Park Running Track',
      city: 'Kuala Lumpur',
      region: 'Klang Valley',
      latitude: 3.1556,
      longitude: 101.7155,
    ),
    VenuePreset(
      name: 'UTeM Sports Complex, Durian Tunggal',
      city: 'Melaka',
      region: 'Melaka',
      latitude: 2.3138,
      longitude: 102.3211,
    ),
    VenuePreset(
      name: 'Stadium Hang Jebat',
      city: 'Melaka',
      region: 'Melaka',
      latitude: 2.2886,
      longitude: 102.2330,
    ),
  ];

  static VenuePreset? matchVenue(String location) {
    final lower = location.trim().toLowerCase();
    if (lower.isEmpty) return null;
    // Match exact/full venue names only so custom addresses aren't mis-pinned by city substring.
    for (final venue in venues) {
      if (lower.contains(venue.name.toLowerCase())) {
        return venue;
      }
    }
    return null;
  }

  static List<AppUser> users() => const [
    AppUser(
      id: demoUserId,
      fullName: 'Aiman Hakim',
      email: 'aiman@uitm.edu.my',
      location: 'Shah Alam, Selangor',
      skillLevel: 'Intermediate',
      availability: 'Weeknights & Weekends',
      favouriteSportIds: [1, 4],
      bio: 'Final-year student looking for casual pickleball and badminton rallies.',
    ),
    AppUser(
      id: 'demo-user-nurul',
      fullName: 'Nurul Aina',
      email: 'nurul@uitm.edu.my',
      location: 'Shah Alam, Selangor',
      skillLevel: 'Intermediate',
      availability: 'Weeknights',
      favouriteSportIds: [4, 6],
      bio: 'Love evening doubles badminton and sunrise 5km park runs.',
    ),
    AppUser(
      id: 'demo-user-jason',
      fullName: 'Jason Tan',
      email: 'jason@sportbuddy.my',
      location: 'Subang Jaya, Selangor',
      skillLevel: 'Advanced',
      availability: 'Weekends',
      favouriteSportIds: [1, 2, 3],
      bio: 'Organising friendly pickleball and padel ladders every weekend.',
    ),
    AppUser(
      id: 'demo-user-priya',
      fullName: 'Priya Nair',
      email: 'priya@sportbuddy.my',
      location: 'Melaka',
      skillLevel: 'Beginner',
      availability: 'Evenings',
      favouriteSportIds: [2, 3],
      bio: 'Just picked up padel and tennis. Happy to join beginner sessions!',
    ),
    AppUser(
      id: 'demo-user-haziq',
      fullName: 'Haziq Omar',
      email: 'haziq@sportbuddy.my',
      location: 'Bangi, Selangor',
      skillLevel: 'Intermediate',
      availability: 'Weekends',
      favouriteSportIds: [5, 4],
      bio: '5-a-side futsal captain, always down for competitive friendly matches.',
    ),
  ];

  static List<SportActivity> activities() {
    final now = DateTime.now();
    DateTime at(int addDays, int hour, int minute) =>
        DateTime(now.year, now.month, now.day + addDays, hour, minute);

    return [
      SportActivity(
        id: 101,
        title: 'Shah Alam Pickleball Social',
        sportId: 1,
        location: 'Kompleks Sukan Negara Shah Alam',
        startsAt: at(1, 20, 0),
        maxPlayers: 8,
        status: 'open',
        createdBy: 'demo-user-jason',
        hostName: 'Jason Tan',
        description:
            'Casual doubles rotation across 2 courts. Spare paddles and outdoor pickleballs available.',
        latitude: 3.0827,
        longitude: 101.5504,
        joinedCount: 6,
        isJoinedByMe: true,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      SportActivity(
        id: 102,
        title: 'Beginner Padel Session',
        sportId: 2,
        location: 'Padel Hub Bangi',
        startsAt: at(2, 17, 30),
        maxPlayers: 4,
        status: 'open',
        createdBy: 'demo-user-priya',
        hostName: 'Priya Nair',
        description:
            'Friendly intro session for first-time padel players. Rackets can be rented at counter.',
        latitude: 2.9420,
        longitude: 101.7750,
        joinedCount: 2,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      SportActivity(
        id: 103,
        title: 'Hang Jebat Morning Tennis',
        sportId: 3,
        location: 'Stadium Hang Jebat, Melaka',
        startsAt: at(3, 7, 30),
        maxPlayers: 4,
        status: 'full',
        createdBy: 'demo-user-jason',
        hostName: 'Jason Tan',
        description:
            'Two-hour baseline drills and doubles sets before it gets too hot.',
        latitude: 2.2886,
        longitude: 102.2330,
        joinedCount: 4,
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      SportActivity(
        id: 104,
        title: 'UTeM Badminton Doubles',
        sportId: 4,
        location: 'UTeM Sports Complex, Durian Tunggal, Melaka',
        startsAt: at(2, 20, 30),
        maxPlayers: 8,
        status: 'open',
        createdBy: 'demo-user-nurul',
        hostName: 'Nurul Aina',
        description:
            'Intermediate social doubles. Shuttlecocks shared equally among players.',
        latitude: 2.3138,
        longitude: 102.3211,
        joinedCount: 5,
        isJoinedByMe: true,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      SportActivity(
        id: 105,
        title: 'Friday 5-a-Side Futsal',
        sportId: 5,
        location: 'Arena Futsal Subang Jaya',
        startsAt: at(4, 21, 0),
        maxPlayers: 10,
        status: 'open',
        createdBy: 'demo-user-haziq',
        hostName: 'Haziq Omar',
        description:
            'Friendly indoor turf futsal. Bring both dark and light jerseys.',
        latitude: 3.0650,
        longitude: 101.5900,
        joinedCount: 8,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      SportActivity(
        id: 106,
        title: 'KLCC Sunrise 5 km Run',
        sportId: 6,
        location: 'KLCC Park Running Track, Kuala Lumpur',
        startsAt: at(5, 6, 30),
        maxPlayers: 15,
        status: 'open',
        createdBy: 'demo-user-nurul',
        hostName: 'Nurul Aina',
        description:
            'Easy conversational pace around the park loop. All paces welcome!',
        latitude: 3.1556,
        longitude: 101.7155,
        joinedCount: 7,
        createdAt: now.subtract(const Duration(hours: 18)),
      ),
    ];
  }

  static List<ActivityComment> comments() {
    final now = DateTime.now();
    return [
      ActivityComment(
        id: 1,
        activityId: 101,
        userId: 'demo-user-nurul',
        authorName: 'Nurul Aina',
        body: 'I will bring extra pickleballs and water!',
        createdAt: now.subtract(const Duration(minutes: 25)),
      ),
      ActivityComment(
        id: 2,
        activityId: 101,
        userId: 'demo-user-haziq',
        authorName: 'Haziq Omar',
        body: 'See you guys at Court 3 around 7:50 PM.',
        createdAt: now.subtract(const Duration(minutes: 10)),
      ),
      ActivityComment(
        id: 3,
        activityId: 104,
        userId: 'demo-user-nurul',
        authorName: 'Nurul Aina',
        body: 'Court 4 and Court 5 are booked under Sport Buddy.',
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
    ];
  }

  static List<ActivityPhoto> photos() {
    final now = DateTime.now();
    return [
      ActivityPhoto(
        id: 1,
        userId: demoUserId,
        uploaderName: 'Aiman Hakim',
        activityId: 101,
        activityTitle: 'Shah Alam Pickleball Social',
        sportId: 1,
        caption: 'Warm-up rally at Shah Alam Court 3 before the doubles set!',
        status: 'approved',
        createdAt: now.subtract(const Duration(minutes: 12)),
      ),
      ActivityPhoto(
        id: 2,
        userId: 'demo-user-nurul',
        uploaderName: 'Nurul Aina',
        activityId: 104,
        activityTitle: 'UTeM Badminton Doubles',
        sportId: 4,
        caption: 'Full-house Friday night smash session at UTeM Sports Complex.',
        status: 'approved',
        createdAt: now.subtract(const Duration(hours: 5)),
      ),
      ActivityPhoto(
        id: 3,
        userId: 'demo-user-haziq',
        uploaderName: 'Haziq Omar',
        activityId: 105,
        activityTitle: 'Friday 5-a-Side Futsal',
        sportId: 5,
        caption: 'Fast 5v5 under the lights at Arena Futsal Subang Jaya!',
        status: 'approved',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
    ];
  }

  static List<CommunityMessage> messages() {
    final now = DateTime.now();
    final dmNurul = buildDirectThreadKey(demoUserId, 'demo-user-nurul');
    return [
      CommunityMessage(
        id: 1,
        threadKey: 'community:general',
        senderId: 'demo-user-jason',
        senderName: 'Jason Tan',
        body: 'Anyone free for extra pickleball slots at Shah Alam tomorrow?',
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
      CommunityMessage(
        id: 2,
        threadKey: 'community:general',
        senderId: 'demo-user-nurul',
        senderName: 'Nurul Aina',
        body: 'Joining the badminton session on Friday first, then pickleball next week!',
        createdAt: now.subtract(const Duration(hours: 2, minutes: 20)),
      ),
      CommunityMessage(
        id: 3,
        threadKey: dmNurul,
        senderId: 'demo-user-nurul',
        senderName: 'Nurul Aina',
        body: 'Hey Aiman! Court 4 is booked for Friday 8:30 PM. Still joining?',
        createdAt: now.subtract(const Duration(minutes: 40)),
      ),
      CommunityMessage(
        id: 4,
        threadKey: dmNurul,
        senderId: demoUserId,
        senderName: 'Aiman Hakim',
        body: 'Yes definitely! I will bring a fresh tube of shuttles.',
        createdAt: now.subtract(const Duration(minutes: 36)),
      ),
      CommunityMessage(
        id: 5,
        threadKey: 'sport:pickleball',
        senderId: 'demo-user-jason',
        senderName: 'Jason Tan',
        body: 'Bringing 2 extra paddles for beginners this week.',
        createdAt: now.subtract(const Duration(hours: 4)),
      ),
    ];
  }
}
