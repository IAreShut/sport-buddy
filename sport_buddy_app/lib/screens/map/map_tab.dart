import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_map/flutter_map.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/app_config.dart';
import '../../data/demo_seed.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../../services/google_maps_loader.dart';
import '../../theme/sport_buddy_theme.dart';
import '../../widgets/neo_button.dart';
import '../../widgets/sport_chip.dart';
import '../../widgets/sport_icon.dart';
import '../../widgets/status_badge.dart';
import '../home/activity_detail_sheet.dart';

class MapTab extends StatefulWidget {
  const MapTab({super.key});

  @override
  State<MapTab> createState() => _MapTabState();
}

class _MapTabState extends State<MapTab> {
  String _region = 'All';
  int? _selectedActivityId;
  final _osmController = MapController();
  gmaps.GoogleMapController? _googleController;
  bool _mapsLoading = false;
  bool _mapsFailed = false;

  bool get _useGoogleMaps =>
      AppConfig.hasGoogleMapsKey && !_mapsLoading && !_mapsFailed;

  @override
  void initState() {
    super.initState();
    if (AppConfig.hasGoogleMapsKey && kIsWeb) {
      _mapsLoading = true;
      _loadWebGoogleMaps();
    }
  }

  Future<void> _loadWebGoogleMaps() async {
    final ready = await ensureGoogleMapsLoaded(AppConfig.googleMapsApiKey);
    if (!mounted) return;
    setState(() {
      _mapsLoading = false;
      _mapsFailed = !ready;
    });
  }

  static const _regions = [
    ('All', LatLng(2.75, 101.85), 8.2),
    ('Klang Valley', LatLng(3.07, 101.64), 10.8),
    ('Melaka', LatLng(2.30, 102.28), 11.4),
  ];

  @override
  void dispose() {
    _osmController.dispose();
    _googleController?.dispose();
    super.dispose();
  }

  bool _matchesRegion(SportActivity activity, String region) {
    if (region == 'All') return true;
    final preset = DemoSeed.matchVenue(activity.location);
    if (preset != null) return preset.region == region;
    final lat = activity.latitude;
    if (lat == null) return false;
    if (region == 'Klang Valley') return lat >= 2.7;
    if (region == 'Melaka') return lat < 2.6;
    return true;
  }

  void _selectRegion(String region, LatLng center, double zoom, bool hasMapped) {
    setState(() {
      _region = region;
      _selectedActivityId = null;
    });
    if (!hasMapped) return;
    if (_useGoogleMaps) {
      _googleController?.animateCamera(
        gmaps.CameraUpdate.newLatLngZoom(
          gmaps.LatLng(center.latitude, center.longitude),
          zoom,
        ),
      );
    } else {
      _osmController.move(center, zoom);
    }
  }

  Future<void> _openDirections(SportActivity activity) async {
    final query = activity.latitude != null && activity.longitude != null
        ? '${activity.latitude},${activity.longitude}'
        : Uri.encodeComponent(activity.location);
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

  void _viewDetail(int activityId) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      sheetAnimationStyle: SportBuddyMotion.sheetStyle(context),
      builder: (_) => ActivityDetailSheet(activityId: activityId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final mapped = state.activities
        .where(
          (a) =>
              a.isUpcoming &&
              a.latitude != null &&
              a.longitude != null &&
              _matchesRegion(a, _region),
        )
        .toList();

    final coordKeys = <String, int>{};
    for (final a in mapped) {
      final k =
          '${a.latitude!.toStringAsFixed(3)},${a.longitude!.toStringAsFixed(3)}';
      coordKeys[k] = (coordKeys[k] ?? 0) + 1;
    }
    final hasOverlappingPins = coordKeys.values.any((count) => count > 1);

    final selected = mapped
            .where((a) => a.id == _selectedActivityId)
            .firstOrNull ??
        (mapped.isNotEmpty ? mapped.first : null);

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
                label:
                    '${mapped.length} ${mapped.length == 1 ? "venue" : "venues"}',
                tone: BadgeTone.info,
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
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
                      final hasRegionPins = state.activities.any(
                        (a) =>
                            a.isUpcoming &&
                            a.latitude != null &&
                            a.longitude != null &&
                            _matchesRegion(a, name),
                      );
                      _selectRegion(name, center, zoom, hasRegionPins);
                    },
                  ),
                );
              }).toList(),
            ),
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
                  if (mapped.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No mapped venues yet. Host a game using a venue preset to see pins here.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    )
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
                    gmaps.GoogleMap(
                      onMapCreated: (controller) =>
                          _googleController = controller,
                      initialCameraPosition: const gmaps.CameraPosition(
                        target: gmaps.LatLng(2.75, 101.85),
                        zoom: 8.2,
                      ),
                      markers: mapped.map((a) {
                        return gmaps.Marker(
                          markerId: gmaps.MarkerId('${a.id}'),
                          position: gmaps.LatLng(a.latitude!, a.longitude!),
                          infoWindow: gmaps.InfoWindow(
                            title: a.title,
                            snippet: a.location,
                          ),
                          onTap: () =>
                              setState(() => _selectedActivityId = a.id),
                        );
                      }).toSet(),
                    )
                  else
                    FlutterMap(
                      mapController: _osmController,
                      options: const MapOptions(
                        initialCenter: LatLng(2.75, 101.85),
                        initialZoom: 8.2,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'my.uitm.sportbuddy.app',
                        ),
                        MarkerLayer(
                          markers: mapped.map((a) {
                            final sport = state.sportById(a.sportId);
                            final isSelected = selected?.id == a.id;
                            return Marker(
                              point: LatLng(a.latitude!, a.longitude!),
                              width: 48,
                              height: 48,
                              child: Semantics(
                                button: true,
                                selected: isSelected,
                                label: '${a.title} at ${a.location}',
                                excludeSemantics: true,
                                child: GestureDetector(
                                  onTap: () => setState(
                                    () => _selectedActivityId = a.id,
                                  ),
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
                                      slug: sport?.slug,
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
                          }).toList(),
                        ),
                      ],
                    ),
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
                  if (hasOverlappingPins)
                    Positioned(
                      left: 10,
                      bottom: 10,
                      child: const StatusBadge(
                        label: 'Some pins share a venue',
                        tone: BadgeTone.warning,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (selected != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: SportBuddyColors.cardOf(context),
                borderRadius: SportBuddyRadii.card,
                border: Border.all(
                  color: SportBuddyColors.inkOf(context),
                  width: 2.5,
                ),
                boxShadow: SportBuddyShadows.featuredCard(context),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: SportBuddyColors.pink,
                          borderRadius: SportBuddyRadii.pill,
                          border: Border.all(
                            color: SportBuddyColors.lightInk,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SportIcon(
                              slug: state.sportById(selected.sportId)?.slug,
                              size: 13,
                              color: SportBuddyColors.lightInk,
                              strokeWidth: 2.2,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              state.sportById(selected.sportId)?.name ?? 'Sport',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: SportBuddyColors.lightInk),
                            ),
                          ],
                        ),
                      ),
                      StatusBadge.forActivity(
                        isFull: selected.isFull,
                        isAlmostFull: selected.isAlmostFull,
                        label: selected.badgeLabel,
                        status: selected.status,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    selected.title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    selected.location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: NeoButton(
                          label: 'View Activity',
                          compact: true,
                          onPressed: () => _viewDetail(selected.id),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: NeoButton(
                          label: 'Get Directions',
                          variant: NeoButtonVariant.secondary,
                          icon: Icons.directions_outlined,
                          compact: true,
                          onPressed: () => _openDirections(selected),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
