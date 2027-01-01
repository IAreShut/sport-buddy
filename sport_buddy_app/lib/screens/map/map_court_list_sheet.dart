import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../../services/location_service.dart';
import '../../theme/sport_buddy_theme.dart';
import '../../widgets/neo_button.dart';
import '../../widgets/sport_chip.dart';
import '../../widgets/sport_icon.dart';
import '../../widgets/status_badge.dart';

class MapCourtListSheet extends StatefulWidget {
  const MapCourtListSheet({
    super.key,
    required this.regionLabel,
    required this.venues,
    required this.initialUserLocation,
    required this.onRequestLocation,
    required this.onSelectOnMap,
    required this.onHostHere,
  });

  final String regionLabel;
  final List<VenuePreset> venues;
  final LatLng? initialUserLocation;
  final Future<LatLng?> Function() onRequestLocation;
  final ValueChanged<VenuePreset> onSelectOnMap;
  final ValueChanged<VenuePreset> onHostHere;

  @override
  State<MapCourtListSheet> createState() => _MapCourtListSheetState();
}

class _MapCourtListSheetState extends State<MapCourtListSheet> {
  final _searchCtrl = TextEditingController();
  int? _selectedSportId;
  LatLng? _userLocation;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    _userLocation = widget.initialUserLocation;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _locate() async {
    setState(() => _locating = true);
    final pos = await widget.onRequestLocation();
    if (!mounted) return;
    setState(() {
      _locating = false;
      if (pos != null) {
        _userLocation = pos;
      }
    });
  }

  List<VenuePreset> _filteredAndSorted() {
    final q = _searchCtrl.text.trim().toLowerCase();
    final filtered = widget.venues.where((v) {
      if (_selectedSportId != null && v.sportId != _selectedSportId) {
        return false;
      }
      if (q.isEmpty) return true;
      return v.name.toLowerCase().contains(q) ||
          v.city.toLowerCase().contains(q) ||
          v.region.toLowerCase().contains(q);
    }).toList();

    final loc = _userLocation;
    filtered.sort((a, b) {
      final aHasCoords = hasVenueCoords(a);
      final bHasCoords = hasVenueCoords(b);
      if (aHasCoords != bHasCoords) return aHasCoords ? -1 : 1;
      if (loc != null && aHasCoords && bHasCoords) {
        final distA = distanceKm(loc, a.latitude!, a.longitude!);
        final distB = distanceKm(loc, b.latitude!, b.longitude!);
        return distA.compareTo(distB);
      }
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final items = _filteredAndSorted();
    final maxHeight = MediaQuery.of(context).size.height * 0.88;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: BoxDecoration(
        color: SportBuddyColors.cardOf(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        border: Border(
          top: BorderSide(color: SportBuddyColors.lineOf(context), width: 2),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: SportBuddyColors.lineOf(context),
                borderRadius: SportBuddyRadii.pill,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Listed Courts',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        Text(
                          '${items.length} ${items.length == 1 ? "court" : "courts"} in ${widget.regionLabel}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    style: IconButton.styleFrom(
                      backgroundColor: SportBuddyColors.softOf(context),
                      minimumSize: const Size(48, 48),
                      side: BorderSide(
                        color: SportBuddyColors.lineOf(context),
                        width: 2,
                      ),
                    ),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: SportBuddyColors.blueOf(context),
                  borderRadius: SportBuddyRadii.row,
                  border: Border.all(
                    color: SportBuddyColors.inkOf(context),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _userLocation != null
                          ? Icons.my_location_rounded
                          : Icons.location_searching_rounded,
                      size: 18,
                      color: SportBuddyColors.inkOf(context),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _userLocation != null
                            ? 'Sorted by nearest court to you'
                            : 'Turn on location to sort courts by distance',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ),
                    if (_userLocation == null) ...[
                      const SizedBox(width: 8),
                      NeoButton(
                        label: 'Locate',
                        compact: true,
                        loading: _locating,
                        onPressed: _locate,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search court or area...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close_rounded, size: 18),
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  SportChip(
                    label: 'All',
                    selected: _selectedSportId == null,
                    onTap: () => setState(() => _selectedSportId = null),
                  ),
                  const SizedBox(width: 8),
                  ...state.sports.map(
                    (s) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: SportChip(
                        sportSlug: s.slug,
                        label: s.name,
                        selected: _selectedSportId == s.id,
                        onTap: () => setState(
                          () => _selectedSportId =
                              _selectedSportId == s.id ? null : s.id,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No courts match your search. Try another area or sport.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final venue = items[index];
                        final sport = state.sportById(venue.sportId);
                        final pinned = hasVenueCoords(venue);
                        final dist = _userLocation != null && pinned
                            ? distanceKm(
                                _userLocation!,
                                venue.latitude!,
                                venue.longitude!,
                              )
                            : null;
                        return _CourtListCard(
                          venue: venue,
                          sport: sport,
                          distanceText:
                              dist != null ? formatDistance(dist) : null,
                          pinned: pinned,
                          onSelect: pinned
                              ? () {
                                  Navigator.of(context).pop();
                                  widget.onSelectOnMap(venue);
                                }
                              : null,
                          onHost: () {
                            Navigator.of(context).pop();
                            widget.onHostHere(venue);
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CourtListCard extends StatelessWidget {
  const _CourtListCard({
    required this.venue,
    required this.sport,
    required this.distanceText,
    required this.pinned,
    required this.onSelect,
    required this.onHost,
  });

  final VenuePreset venue;
  final SportCategory? sport;
  final String? distanceText;
  final bool pinned;
  final VoidCallback? onSelect;
  final VoidCallback onHost;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SportBuddyColors.bgOf(context),
        borderRadius: SportBuddyRadii.row,
        border: Border.all(
          color: SportBuddyColors.lineOf(context),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (sport != null) ...[
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: SportBuddyColors.softOf(context),
                    borderRadius: SportBuddyRadii.highlight,
                    border: Border.all(
                      color: SportBuddyColors.lineOf(context),
                      width: 1.5,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: SportIcon(
                    slug: sport!.slug,
                    size: 18,
                    color: SportBuddyColors.inkOf(context),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      venue.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      venue.city.isNotEmpty
                          ? '${venue.city} · ${venue.region}'
                          : venue.region,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (distanceText != null)
                StatusBadge(
                  label: distanceText!,
                  tone: BadgeTone.info,
                  icon: Icons.near_me_outlined,
                )
              else if (!pinned)
                const StatusBadge(
                  label: 'Unpinned',
                  tone: BadgeTone.warning,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              if (onSelect != null) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onSelect,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                    ),
                    icon: const Icon(Icons.pin_drop_outlined, size: 16),
                    label: const Text('Show Pin'),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: NeoButton(
                  label: 'Host Here',
                  icon: Icons.add_circle_outline_rounded,
                  compact: true,
                  fullWidth: true,
                  onPressed: onHost,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (onSelect == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onSelect,
        borderRadius: SportBuddyRadii.row,
        child: content,
      ),
    );
  }
}
