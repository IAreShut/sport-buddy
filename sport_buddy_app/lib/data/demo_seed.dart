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

  static const List<VenuePreset> klangValleyVenues = [
    // Padel (sportId: 2)
    VenuePreset(sportId: 2, name: 'ASCARO Padel & Social Club', city: 'Bandar Utama, Petaling Jaya', region: 'Klang Valley', latitude: 3.1502, longitude: 101.6153),
    VenuePreset(sportId: 2, name: 'City Padel KL', city: 'KLCC, Kuala Lumpur', region: 'Klang Valley', latitude: 3.1578, longitude: 101.7135),
    VenuePreset(sportId: 2, name: 'Joy Division Padel', city: 'Petaling Jaya', region: 'Klang Valley', latitude: 3.0886, longitude: 101.6331),
    VenuePreset(sportId: 2, name: 'PadelDepot', city: 'Sentul, Kuala Lumpur', region: 'Klang Valley', latitude: 3.1812, longitude: 101.6835),
    VenuePreset(sportId: 2, name: 'Padelground', city: 'Bukit Kiara, Kuala Lumpur', region: 'Klang Valley', latitude: 3.1432, longitude: 101.6421),
    VenuePreset(sportId: 2, name: 'Pop Padel', city: 'Bamboo Hills, Kuala Lumpur', region: 'Klang Valley', latitude: 3.1975, longitude: 101.6854),
    VenuePreset(sportId: 2, name: 'Jom Padel', city: 'Jalan Ampang, Kuala Lumpur', region: 'Klang Valley', latitude: 3.1598, longitude: 101.7383),
    VenuePreset(sportId: 2, name: 'The Rally Padel Club', city: 'Quill City Mall, Kuala Lumpur', region: 'Klang Valley', latitude: 3.1572, longitude: 101.7001),
    VenuePreset(sportId: 2, name: 'Skycourts Padel & Pickle', city: 'KLCC, Kuala Lumpur', region: 'Klang Valley', latitude: 3.1581, longitude: 101.7162),
    VenuePreset(sportId: 2, name: 'Reserve Pickle & Padel', city: 'Kota Damansara, Selangor', region: 'Klang Valley', latitude: 3.1551, longitude: 101.5897),
    // Pickleball (sportId: 1)
    VenuePreset(sportId: 1, name: 'Pickle Social Club', city: 'Bukit Kiara, Kuala Lumpur', region: 'Klang Valley', latitude: 3.14085, longitude: 101.64397),
    VenuePreset(sportId: 1, name: 'PickleDepot', city: 'Sentul, Kuala Lumpur', region: 'Klang Valley', latitude: 3.18302, longitude: 101.68780),
    VenuePreset(sportId: 1, name: 'Stadium Pickleball KWC', city: 'Pudu, Kuala Lumpur', region: 'Klang Valley', latitude: 3.13610, longitude: 101.70843),
    VenuePreset(sportId: 1, name: 'Hyprground', city: 'Seksyen 19, Petaling Jaya', region: 'Klang Valley'),
    VenuePreset(sportId: 1, name: 'Grand Rally Pickleball', city: 'Seksyen 7, Shah Alam', region: 'Klang Valley', latitude: 3.06570, longitude: 101.48887),
    VenuePreset(sportId: 1, name: 'Pickle Point', city: 'Sungai Penchala, Kuala Lumpur', region: 'Klang Valley'),
    VenuePreset(sportId: 1, name: 'Pickle In The Sky', city: 'Bukit Ceylon, Kuala Lumpur', region: 'Klang Valley', latitude: 3.15048, longitude: 101.70724),
    VenuePreset(sportId: 1, name: 'KL City Pickleball', city: 'Kampung Pandan, Kuala Lumpur', region: 'Klang Valley', latitude: 3.13860, longitude: 101.72462),
    VenuePreset(sportId: 1, name: '9Pickle', city: 'Setia Alam, Selangor', region: 'Klang Valley'),
    VenuePreset(sportId: 1, name: 'DINKiT Pickleball', city: 'Kota Kemuning, Shah Alam', region: 'Klang Valley'),
    // Futsal (sportId: 5)
    VenuePreset(sportId: 5, name: 'Republic of Futsal', city: 'Seksyen 51A, Petaling Jaya', region: 'Klang Valley'),
    VenuePreset(sportId: 5, name: 'Futsalhub @ Sunsuria Avenue', city: 'Kota Damansara, Selangor', region: 'Klang Valley', latitude: 3.1551, longitude: 101.5897),
    VenuePreset(sportId: 5, name: 'The Sports Barn PJ', city: 'Petaling Jaya', region: 'Klang Valley'),
    VenuePreset(sportId: 5, name: 'Centre Mart Futsal Centre', city: 'Setapak, Kuala Lumpur', region: 'Klang Valley'),
    VenuePreset(sportId: 5, name: 'Galacticos de Futsal', city: 'Ampang, Selangor', region: 'Klang Valley', latitude: 3.10768, longitude: 101.75155),
    VenuePreset(sportId: 5, name: 'BBC Best Bola Challenger Futsal Center', city: 'Setapak, Kuala Lumpur', region: 'Klang Valley'),
    VenuePreset(sportId: 5, name: 'Sports Seven Futsal Centre', city: 'Wangsa Maju, Kuala Lumpur', region: 'Klang Valley', latitude: 3.20465, longitude: 101.72747),
    VenuePreset(sportId: 5, name: 'Padang @ 1 Utama', city: 'Bandar Utama, Petaling Jaya', region: 'Klang Valley', latitude: 3.1502, longitude: 101.6153),
    VenuePreset(sportId: 5, name: 'LGM Futsal Court', city: 'Jalan Ampang, Kuala Lumpur', region: 'Klang Valley'),
    VenuePreset(sportId: 5, name: 'Dwi Emas Sports Complex', city: 'Seksyen 14, Shah Alam', region: 'Klang Valley', latitude: 3.07294, longitude: 101.52479),
    // Tennis (sportId: 3)
    VenuePreset(sportId: 3, name: 'Tun Razak National Tennis Centre', city: 'Jalan Duta, Kuala Lumpur', region: 'Klang Valley', latitude: 3.17427, longitude: 101.67654),
    VenuePreset(sportId: 3, name: 'Kompleks Sukan Titiwangsa', city: 'Titiwangsa, Kuala Lumpur', region: 'Klang Valley', latitude: 3.17566, longitude: 101.70578),
    VenuePreset(sportId: 3, name: 'Kompleks Sukan Bangsar', city: 'Bangsar, Kuala Lumpur', region: 'Klang Valley', latitude: 3.13368, longitude: 101.66792),
    VenuePreset(sportId: 3, name: 'Duta International Tennis Academy', city: 'Jalan Duta, Kuala Lumpur', region: 'Klang Valley', latitude: 3.17391, longitude: 101.67620),
    VenuePreset(sportId: 3, name: 'Kuala Lumpur Indoor Courts (KLIC)', city: 'Chow Kit, Kuala Lumpur', region: 'Klang Valley'),
    VenuePreset(sportId: 3, name: 'Pusat Komuniti Bukit Bandaraya', city: 'Bangsar, Kuala Lumpur', region: 'Klang Valley', latitude: 3.13841, longitude: 101.65903),
    VenuePreset(sportId: 3, name: 'Pusat Komuniti Taman Tun Dr Ismail', city: 'TTDI, Kuala Lumpur', region: 'Klang Valley', latitude: 3.14820, longitude: 101.62226),
    VenuePreset(sportId: 3, name: 'Rekt-It Club', city: 'Jalan Ipoh, Kuala Lumpur', region: 'Klang Valley'),
    VenuePreset(sportId: 3, name: 'Ace Tennis Academy', city: 'Petaling Jaya, Selangor', region: 'Klang Valley'),
    VenuePreset(sportId: 3, name: 'Time To Tennis @ Citta Mall', city: 'Ara Damansara, Selangor', region: 'Klang Valley'),
    // Badminton (sportId: 4)
    VenuePreset(sportId: 4, name: 'W (Sentul) Badminton Centre', city: 'Sentul, Kuala Lumpur', region: 'Klang Valley', latitude: 3.20217, longitude: 101.68861),
    VenuePreset(sportId: 4, name: 'Setapak Badminton Centre', city: 'Setapak, Kuala Lumpur', region: 'Klang Valley', latitude: 3.19750, longitude: 101.72369),
    VenuePreset(sportId: 4, name: 'OUG Shuttle Bug Sports Centre', city: 'Taman OUG, Kuala Lumpur', region: 'Klang Valley', latitude: 3.07220, longitude: 101.67440),
    VenuePreset(sportId: 4, name: 'Pioneer Badminton Academy', city: 'Shamelin, Kuala Lumpur', region: 'Klang Valley', latitude: 3.12214, longitude: 101.74002),
    VenuePreset(sportId: 4, name: 'Pro One Badminton Centre', city: 'Wangsa Maju, Kuala Lumpur', region: 'Klang Valley', latitude: 3.20052, longitude: 101.72547),
    VenuePreset(sportId: 4, name: 'Lavana 3 Badminton Centre', city: 'Kepong, Kuala Lumpur', region: 'Klang Valley', latitude: 3.20872, longitude: 101.63982),
    VenuePreset(sportId: 4, name: 'Sports Arena Sentosa', city: 'Taman Sri Sentosa, Kuala Lumpur', region: 'Klang Valley', latitude: 3.08091, longitude: 101.66329),
    VenuePreset(sportId: 4, name: 'Medalist International Sports Centre', city: 'Puchong, Selangor', region: 'Klang Valley', latitude: 3.02478, longitude: 101.60192),
    VenuePreset(sportId: 4, name: 'Cheras Badminton Centre', city: 'Seri Kembangan, Selangor', region: 'Klang Valley'),
    VenuePreset(sportId: 4, name: 'FBSA by Nuova Sport Arena', city: 'Shah Alam, Selangor', region: 'Klang Valley'),
    // Running (sportId: 6)
    VenuePreset(sportId: 6, name: 'KLCC Park', city: 'KLCC, Kuala Lumpur', region: 'Klang Valley', latitude: 3.1556, longitude: 101.7148),
    VenuePreset(sportId: 6, name: 'Taman Tasik Titiwangsa', city: 'Titiwangsa, Kuala Lumpur', region: 'Klang Valley', latitude: 3.1781, longitude: 101.7078),
    VenuePreset(sportId: 6, name: 'Perdana Botanical Gardens', city: 'Tasik Perdana, Kuala Lumpur', region: 'Klang Valley', latitude: 3.1438, longitude: 101.6844),
    VenuePreset(sportId: 6, name: 'Desa ParkCity Central Park', city: 'Desa ParkCity, Kuala Lumpur', region: 'Klang Valley', latitude: 3.1864, longitude: 101.6318),
    VenuePreset(sportId: 6, name: 'Bukit Jalil Recreational Park', city: 'Bukit Jalil, Kuala Lumpur', region: 'Klang Valley', latitude: 3.0529, longitude: 101.6758),
    VenuePreset(sportId: 6, name: 'Bukit Kiara Park', city: 'TTDI, Kuala Lumpur', region: 'Klang Valley', latitude: 3.1479, longitude: 101.6327),
    VenuePreset(sportId: 6, name: 'Kepong Metropolitan Park', city: 'Kepong, Kuala Lumpur', region: 'Klang Valley', latitude: 3.2239, longitude: 101.6448),
    VenuePreset(sportId: 6, name: 'Taman Tasik Permaisuri', city: 'Cheras, Kuala Lumpur', region: 'Klang Valley', latitude: 3.0960, longitude: 101.7197),
    VenuePreset(sportId: 6, name: 'Taman Jaya', city: 'Petaling Jaya, Selangor', region: 'Klang Valley', latitude: 3.1035, longitude: 101.6450),
    VenuePreset(sportId: 6, name: 'Taman Tasik Shah Alam', city: 'Shah Alam, Selangor', region: 'Klang Valley', latitude: 3.0758, longitude: 101.5161),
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
}
