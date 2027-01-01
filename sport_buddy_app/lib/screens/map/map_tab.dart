import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_map/flutter_map.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/app_config.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../../services/google_maps_loader.dart';
import '../../services/location_service.dart';
import '../../theme/sport_buddy_theme.dart';
import '../../widgets/neo_button.dart';
import '../../widgets/sport_chip.dart';
import '../../widgets/sport_icon.dart';
import '../../widgets/status_badge.dart';
import '../home/activity_detail_sheet.dart';
import '../home/host_activity_sheet.dart';
import 'map_court_list_sheet.dart';
import 'map_preview_cards.dart';

class MapTab extends StatefulWidget {
  const MapTab({
    super.key,
    this.locationFetcher,
    this.autoLocate = true,
  });

  final LocationFetcher? locationFetcher;
  final bool autoLocate;

  @override
  State<MapTab> createState() => _MapTabState();
}

class _MapTabState extends State<MapTab> {
  bool _showCourts = true;
  String _region = 'All';
  String? _selectedVenueKey;
  int? _selectedActivityId;
  final _osmController = MapController();
  gmaps.GoogleMapController? _googleController;
  bool _mapsLoading = false;
  bool _mapsFailed = false;
  LatLng? _userLocation;
  bool _locating = false;

  bool get _useGoogleMaps =>
      AppConfig.hasGoogleMapsKey && !_mapsLoading && !_mapsFailed;

  static const _regions = [
    ('All', LatLng(2.75, 101.85), 8.2),
    ('Klang Valley', LatLng(3.12, 101.66), 10.8),
    ('Melaka', LatLng(2.30, 102.28), 11.4),
  ];

  @override
  void initState() {
    super.initState();
    if (AppConfig.hasGoogleMapsKey && kIsWeb) {
      _mapsLoading = true;
      _loadWebGoogleMaps();
    }
    if (widget.autoLocate) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _locateUser(requestPermission: false);
      });
    }
  }

  @override
  void dispose() {
    _osmController.dispose();
    _googleController?.dispose();
    super.dispose();
  }

  Future<void> _loadWebGoogleMaps() async {
    final ready = await ensureGoogleMapsLoaded(AppConfig.googleMapsApiKey);
    if (!mounted) return;
    setState(() {
      _mapsLoading = false;
      _mapsFailed = !ready;
    });
  }

  Future<LatLng?> _locateUser({required bool requestPermission}) async {
    if (_locating) return _userLocation;
    if (requestPermission) {
      setState(() => _locating = true);
    }
    final fetcher = widget.locationFetcher ?? fetchCurrentLocation;
    final result = await fetcher(requestPermission: requestPermission);
    if (!mounted) return result.position;
    setState(() {
      _locating = false;
      if (result.position != null) {
        _userLocation = result.position;
        if (_showCourts) _selectedVenueKey = null;
      }
    });
    if (result.position != null) {
      if (requestPermission) {
        _moveCamera(result.position!, 12.2);
      }
    } else if (requestPermission && result.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.errorMessage!)),
      );
    }
    return result.position;
  }

  void _moveCamera(LatLng target, double zoom) {
    if (_useGoogleMaps) {
      _googleController?.animateCamera(
        gmaps.CameraUpdate.newLatLngZoom(
          gmaps.LatLng(target.latitude, target.longitude),
          zoom,
        ),
      );
    } else {
      try {
        _osmController.move(target, zoom);
      } catch (_) {
        // Ignore if OSM map controller is not attached yet.
      }
    }
  }

  bool _matchesVenueRegion(VenuePreset venue, String region) {
    if (region == 'All') return true;
    final normalized = venue.region.trim().toLowerCase();
    if (normalized.isNotEmpty) {
      return normalized == region.toLowerCase();
    }
    final lat = venue.latitude;
    if (lat == null) return false;
    return region == 'Klang Valley' ? lat >= 2.7 : lat < 2.6;
  }

  bool _matchesActivityRegion(
    AppState state,
    SportActivity activity,
    String region,
  ) {
    if (region == 'All') return true;
    final preset = state.matchVenue(activity.location);
    if (preset != null) return _matchesVenueRegion(preset, region);
    final lat = activity.latitude;
    if (lat == null) return false;
    return region == 'Klang Valley' ? lat >= 2.7 : lat < 2.6;
  }

  List<VenuePreset> _regionVenues(AppState state, String region) {
    return state.venues.where((v) => _matchesVenueRegion(v, region)).toList();
  }

  List<VenuePreset> _sortedMappedVenues(List<VenuePreset> regionVenues) {
    final pinned = regionVenues.where(hasVenueCoords).toList();
    final loc = _userLocation;
    if (loc != null) {
      pinned.sort(
        (a, b) => distanceKm(loc, a.latitude!, a.longitude!)
            .compareTo(distanceKm(loc, b.latitude!, b.longitude!)),
      );
    } else {
      pinned.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
    }
    return pinned;
  }

  Future<void> _openDirections({
    required String queryText,
    double? latitude,
    double? longitude,
  }) async {
    final query = latitude != null && longitude != null
        ? '$latitude,$longitude'
        : Uri.encodeComponent(queryText);
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$query',
    );
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open Google Maps.')),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open Google Maps.')),
      );
    }
  }

  void _openHostAtVenue(VenuePreset venue) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      sheetAnimationStyle: SportBuddyMotion.sheetStyle(context),
      builder: (_) => HostActivitySheet(initialVenue: venue),
    );
  }

  void _openCourtList(List<VenuePreset> regionVenues) {
    final regionLabel = _region == 'All' ? 'All Malaysia' : _region;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      sheetAnimationStyle: SportBuddyMotion.sheetStyle(context),
      builder: (_) => MapCourtListSheet(
        regionLabel: regionLabel,
        venues: regionVenues,
        initialUserLocation: _userLocation,
        onRequestLocation: () => _locateUser(requestPermission: true),
        onSelectOnMap: (venue) {
          setState(() {
            _showCourts = true;
            _selectedVenueKey = venueKey(venue);
          });
          if (hasVenueCoords(venue)) {
            _moveCamera(LatLng(venue.latitude!, venue.longitude!), 14.0);
          }
        },
        onHostHere: _openHostAtVenue,
      ),
    );
  }

  void _viewDetail(int activityId) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      sheetAnimationStyle: SportBuddyMotion.sheetStyle(context),
      builder: (_) => ActivityDetailSheet(activityId: activityId),
    );
  }

  bool _checkOverlaps(Iterable<(double, double)> coords) {
    final keys = <String, int>{};
    for (final (lat, lng) in coords) {
      final k = '${lat.toStringAsFixed(3)},${lng.toStringAsFixed(3)}';
      keys[k] = (keys[k] ?? 0) + 1;
    }
    return keys.values.any((count) => count > 1);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final regionVenues = _regionVenues(state, _region);
    final mappedCourts = _sortedMappedVenues(regionVenues);
    final mappedActivities = state.activities
        .where(
          (a) =>
              a.isUpcoming &&
              a.latitude != null &&
              a.longitude != null &&
              _matchesActivityRegion(state, a, _region),
        )
        .toList();

    final selectedCourt = mappedCourts
            .where((v) => venueKey(v) == _selectedVenueKey)
            .firstOrNull ??
        (mappedCourts.isNotEmpty ? mappedCourts.first : null);
    final selectedActivity = mappedActivities
            .where((a) => a.id == _selectedActivityId)
            .firstOrNull ??
        (mappedActivities.isNotEmpty ? mappedActivities.first : null);

    final countValue = _showCourts ? mappedCourts.length : mappedActivities.length;
    final countNoun = _showCourts
        ? (countValue == 1 ? 'court' : 'courts')
        : (countValue == 1 ? 'venue' : 'venues');
    final hasPins = _showCourts
        ? mappedCourts.isNotEmpty || _userLocation != null
        : mappedActivities.isNotEmpty || _userLocation != null;
    final hasOverlaps = _showCourts
        ? _checkOverlaps(mappedCourts.map((v) => (v.latitude!, v.longitude!)))
        : _checkOverlaps(
            mappedActivities.map((a) => (a.latitude!, a.longitude!)),
          );

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Sports Venues',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              StatusBadge(
                label: '$countValue $countNoun',
                tone: BadgeTone.info,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: SportBuddyColors.softOf(context),
              borderRadius: SportBuddyRadii.pill,
              border: Border.all(
                color: SportBuddyColors.lineOf(context),
                width: 2,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _ModePill(
                    label: 'Courts',
                    active: _showCourts,
                    onTap: () => setState(() => _showCourts = true),
                  ),
                ),
                Expanded(
                  child: _ModePill(
                    label: 'Games',
                    active: !_showCourts,
                    onTap: () => setState(() => _showCourts = false),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _regions.map((item) {
                      final (name, center, zoom) = item;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: SportChip(
                          label: name == 'All' ? 'All Malaysia' : name,
                          selected: _region == name,
                          onTap: () {
                            setState(() {
                              _region = name;
                              _selectedVenueKey = null;
                              _selectedActivityId = null;
                            });
                            _moveCamera(center, zoom);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              if (_showCourts) ...[
                const SizedBox(width: 6),
                Semantics(
                  button: true,
                  label: 'View all ${regionVenues.length} courts in list',
                  excludeSemantics: true,
                  child: OutlinedButton.icon(
                    onPressed: () => _openCourtList(regionVenues),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: const RoundedRectangleBorder(
                        borderRadius: SportBuddyRadii.pill,
                      ),
                    ),
                    icon: const Icon(Icons.format_list_bulleted_rounded, size: 18),
                    label: Text('List (${regionVenues.length})'),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: SportBuddyRadii.card,
                border: Border.all(
                  color: SportBuddyColors.inkOf(context),
                  width: 2.5,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  if (!hasPins)
                    _buildEmptyState(context)
                  else if (AppConfig.hasGoogleMapsKey && _mapsLoading)
                    Center(
                      child: Semantics(
                        liveRegion: true,
                        label: 'Loading Google Maps',
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(
                              color: SportBuddyColors.pink,
                              strokeWidth: 2.5,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Loading Google Maps...',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (_useGoogleMaps)
                    _buildGoogleMap(
                      state,
                      mappedCourts,
                      mappedActivities,
                    )
                  else
                    _buildOsmMap(
                      context,
                      state,
                      mappedCourts,
                      mappedActivities,
                      selectedCourt,
                      selectedActivity,
                    ),
                  if (hasPins)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: StatusBadge(
                        label: _useGoogleMaps
                            ? 'Google Maps'
                            : AppConfig.hasGoogleMapsKey && _mapsFailed
                                ? 'OSM Fallback'
                                : 'OSM Preview',
                        tone: AppConfig.hasGoogleMapsKey && _mapsFailed
                            ? BadgeTone.warning
                            : BadgeTone.info,
                        icon: AppConfig.hasGoogleMapsKey && _mapsFailed
                            ? Icons.warning_amber_rounded
                            : null,
                      ),
                    ),
                  if (hasOverlaps && hasPins)
                    const Positioned(
                      left: 10,
                      bottom: 10,
                      child: StatusBadge(
                        label: 'Some pins share a venue',
                        tone: BadgeTone.warning,
                      ),
                    ),
                  Positioned(
                    right: 10,
                    bottom: 10,
                    child: Semantics(
                      button: true,
                      label: 'Find my current location',
                      excludeSemantics: true,
                      child: Material(
                        color: _userLocation != null
                            ? SportBuddyColors.blueOf(context)
                            : SportBuddyColors.cardOf(context),
                        shape: CircleBorder(
                          side: BorderSide(
                            color: SportBuddyColors.inkOf(context),
                            width: 2,
                          ),
                        ),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => _locateUser(requestPermission: true),
                          child: SizedBox(
                            width: 48,
                            height: 48,
                            child: Center(
                              child: _locating
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: SportBuddyColors.pink,
                                      ),
                                    )
                                  : Icon(
                                      _userLocation != null
                                          ? Icons.my_location_rounded
                                          : Icons.location_searching_rounded,
                                      size: 22,
                                      color: SportBuddyColors.inkOf(context),
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_showCourts && selectedCourt != null) ...[
            const SizedBox(height: 12),
            CourtPreviewCard(
              venue: selectedCourt,
              sport: state.sportById(selectedCourt.sportId),
              distanceText: _userLocation != null && hasVenueCoords(selectedCourt)
                  ? formatDistance(
                      distanceKm(
                        _userLocation!,
                        selectedCourt.latitude!,
                        selectedCourt.longitude!,
                      ),
                    )
                  : null,
              onHostHere: () => _openHostAtVenue(selectedCourt),
              onDirections: () => _openDirections(
                queryText: selectedCourt.name,
                latitude: selectedCourt.latitude,
                longitude: selectedCourt.longitude,
              ),
            ),
          ] else if (!_showCourts && selectedActivity != null) ...[
            const SizedBox(height: 12),
            ActivityPreviewCard(
              activity: selectedActivity,
              sport: state.sportById(selectedActivity.sportId),
              distanceText: _userLocation != null
                  ? formatDistance(
                      distanceKm(
                        _userLocation!,
                        selectedActivity.latitude!,
                        selectedActivity.longitude!,
                      ),
                    )
                  : null,
              onViewDetail: () => _viewDetail(selectedActivity.id),
              onDirections: () => _openDirections(
                queryText: selectedActivity.location,
                latitude: selectedActivity.latitude,
                longitude: selectedActivity.longitude,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _showCourts
                  ? 'No mapped courts in this area yet. Open the list to browse unpinned courts.'
                  : 'No upcoming games pinned here yet. Browse listed courts to host one.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (!_showCourts) ...[
              const SizedBox(height: 12),
              NeoButton(
                label: 'Browse Courts',
                compact: true,
                onPressed: () => setState(() => _showCourts = true),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildGoogleMap(
    AppState state,
    List<VenuePreset> mappedCourts,
    List<SportActivity> mappedActivities,
  ) {
    final markers = <gmaps.Marker>{};
    if (_userLocation != null) {
      markers.add(
        gmaps.Marker(
          markerId: const gmaps.MarkerId('user-current-location'),
          position: gmaps.LatLng(
            _userLocation!.latitude,
            _userLocation!.longitude,
          ),
          icon: gmaps.BitmapDescriptor.defaultMarkerWithHue(
            gmaps.BitmapDescriptor.hueAzure,
          ),
          infoWindow: const gmaps.InfoWindow(title: 'You are here'),
        ),
      );
    }

    if (_showCourts) {
      for (final v in mappedCourts) {
        final key = venueKey(v);
        markers.add(
          gmaps.Marker(
            markerId: gmaps.MarkerId('venue-$key'),
            position: gmaps.LatLng(v.latitude!, v.longitude!),
            infoWindow: gmaps.InfoWindow(
              title: v.name,
              snippet: v.city,
            ),
            onTap: () => setState(() => _selectedVenueKey = key),
          ),
        );
      }
    } else {
      for (final a in mappedActivities) {
        markers.add(
          gmaps.Marker(
            markerId: gmaps.MarkerId('activity-${a.id}'),
            position: gmaps.LatLng(a.latitude!, a.longitude!),
            infoWindow: gmaps.InfoWindow(
              title: a.title,
              snippet: a.location,
            ),
            onTap: () => setState(() => _selectedActivityId = a.id),
          ),
        );
      }
    }

    final initialTarget = _userLocation ?? const LatLng(2.75, 101.85);
    final initialZoom = _userLocation != null ? 11.5 : 8.2;

    return gmaps.GoogleMap(
      onMapCreated: (controller) => _googleController = controller,
      myLocationButtonEnabled: false,
      initialCameraPosition: gmaps.CameraPosition(
        target: gmaps.LatLng(initialTarget.latitude, initialTarget.longitude),
        zoom: initialZoom,
      ),
      markers: markers,
    );
  }

  Widget _buildOsmMap(
    BuildContext context,
    AppState state,
    List<VenuePreset> mappedCourts,
    List<SportActivity> mappedActivities,
    VenuePreset? selectedCourt,
    SportActivity? selectedActivity,
  ) {
    final markers = <Marker>[];
    if (_showCourts) {
      for (final v in mappedCourts) {
        final sport = state.sportById(v.sportId);
        final isSelected =
            selectedCourt != null && venueKey(selectedCourt) == venueKey(v);
        markers.add(
          _buildOsmPin(
            context: context,
            point: LatLng(v.latitude!, v.longitude!),
            label: '${v.name} in ${v.city}',
            slug: sport?.slug,
            isSelected: isSelected,
            onTap: () => setState(() => _selectedVenueKey = venueKey(v)),
          ),
        );
      }
    } else {
      for (final a in mappedActivities) {
        final sport = state.sportById(a.sportId);
        final isSelected = selectedActivity?.id == a.id;
        markers.add(
          _buildOsmPin(
            context: context,
            point: LatLng(a.latitude!, a.longitude!),
            label: '${a.title} at ${a.location}',
            slug: sport?.slug,
            isSelected: isSelected,
            onTap: () => setState(() => _selectedActivityId = a.id),
          ),
        );
      }
    }

    if (_userLocation != null) {
      markers.add(
        Marker(
          point: _userLocation!,
          width: 28,
          height: 28,
          child: Semantics(
            label: 'Your current location',
            child: Container(
              decoration: BoxDecoration(
                color: SportBuddyColors.blueDark,
                shape: BoxShape.circle,
                border: Border.all(
                  color: SportBuddyColors.lightCard,
                  width: 3,
                ),
              ),
            ),
          ),
        ),
      );
    }

    final initialCenter = _userLocation ?? const LatLng(2.75, 101.85);
    final initialZoom = _userLocation != null ? 11.5 : 8.2;

    return FlutterMap(
      mapController: _osmController,
      options: MapOptions(
        initialCenter: initialCenter,
        initialZoom: initialZoom,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'my.uitm.sportbuddy.app',
        ),
        MarkerLayer(markers: markers),
      ],
    );
  }

  Marker _buildOsmPin({
    required BuildContext context,
    required LatLng point,
    required String label,
    required String? slug,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Marker(
      point: point,
      width: 48,
      height: 48,
      child: Semantics(
        button: true,
        selected: isSelected,
        label: label,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              color: isSelected
                  ? SportBuddyColors.pink
                  : SportBuddyColors.cardOf(context),
              shape: BoxShape.circle,
              border: Border.all(
                color: SportBuddyColors.inkOf(context),
                width: 2.5,
              ),
            ),
            alignment: Alignment.center,
            child: SportIcon(
              slug: slug,
              size: 22,
              color: isSelected
                  ? SportBuddyColors.lightInk
                  : SportBuddyColors.inkOf(context),
              strokeWidth: 2.2,
            ),
          ),
        ),
      ),
    );
  }
}

class _ModePill extends StatelessWidget {
  const _ModePill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: active,
      label: label,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: SportBuddyMotion.resolve(context, SportBuddyMotion.snappy),
        curve: SportBuddyMotion.spring,
        decoration: BoxDecoration(
          color: active ? SportBuddyColors.pink : Colors.transparent,
          borderRadius: SportBuddyRadii.pill,
          border: active
              ? Border.all(color: SportBuddyColors.lightInk, width: 1.5)
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: SportBuddyRadii.pill,
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              alignment: Alignment.center,
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: active
                      ? SportBuddyColors.lightInk
                      : SportBuddyColors.inkOf(context),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
