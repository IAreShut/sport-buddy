import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../../theme/sport_buddy_theme.dart';
import '../../widgets/motion_entrance.dart';
import '../../widgets/neo_button.dart';
import '../../widgets/sport_chip.dart';
import '../../widgets/sport_icon.dart';
import '../../widgets/ui_states.dart';
import '../chats/chat_room_screen.dart';
import 'photo_feed_section.dart';
import 'upload_photo_sheet.dart';

class ExploreTab extends StatefulWidget {
  const ExploreTab({super.key});

  @override
  State<ExploreTab> createState() => _ExploreTabState();
}

class _ExploreTabState extends State<ExploreTab> {
  bool _showPhotos = false;
  int? _filterSportId;
  String? _filterSkill;

  static const _skills = ['Any', 'Beginner', 'Intermediate', 'Advanced'];

  Future<void> _openUpload() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      sheetAnimationStyle: SportBuddyMotion.sheetStyle(context),
      builder: (_) => const UploadPhotoSheet(),
    );
  }

  void _messagePlayer(AppUser mate) {
    final me = context.read<AppState>().currentUser;
    if (me == null) return;
    final threadKey = buildDirectThreadKey(me.id, mate.id);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatRoomScreen(
          threadKey: threadKey,
          title: mate.fullName,
          subtitle: mate.skillLevel,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return RefreshIndicator(
      color: SportBuddyColors.pink,
      onRefresh: state.refreshAll,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
        children: [
          Text('Explore', style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: 12),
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
                  child: _TabPill(
                    label: 'Find Teammates',
                    active: !_showPhotos,
                    onTap: () => setState(() => _showPhotos = false),
                  ),
                ),
                Expanded(
                  child: _TabPill(
                    label: 'Photo Feed',
                    active: _showPhotos,
                    onTap: () => setState(() => _showPhotos = true),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (!_showPhotos) ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  SportChip(
                    label: 'All',
                    selected: _filterSportId == null,
                    onTap: () => setState(() => _filterSportId = null),
                  ),
                  const SizedBox(width: 8),
                  ...state.sports.map(
                    (s) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: SportChip(
                        sportSlug: s.slug,
                        label: s.name,
                        selected: _filterSportId == s.id,
                        onTap: () => setState(
                          () => _filterSportId =
                              _filterSportId == s.id ? null : s.id,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(right: 12),
              child: Row(
                children: _skills.map((skill) {
                  final active =
                      (skill == 'Any' && _filterSkill == null) ||
                      _filterSkill == skill;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: SportChip(
                      label: skill == 'Any' ? 'Any Skill' : skill,
                      selected: active,
                      onTap: () => setState(
                        () => _filterSkill = skill == 'Any' ? null : skill,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
            ..._buildTeammateCards(context, state),
          ] else ...[
            NeoButton(
              label: 'Upload Game Photo',
              icon: Icons.add_a_photo_outlined,
              fullWidth: true,
              onPressed: _openUpload,
            ),
            const SizedBox(height: 16),
            PhotoFeedSection(state: state),
          ],
        ],
      ),
    );
  }

  List<Widget> _buildTeammateCards(BuildContext context, AppState state) {
    final filtered = state.teammates.where((m) {
      final sportOk =
          _filterSportId == null ||
          m.favouriteSportIds.contains(_filterSportId);
      final skillOk =
          _filterSkill == null ||
          m.skillLevel.toLowerCase() == _filterSkill!.toLowerCase();
      return sportOk && skillOk;
    }).toList();

    if (filtered.isEmpty) {
      return [
        EmptyStateCard(
          icon: Icons.groups_outlined,
          title: 'No matching teammates',
          message: 'Try another sport or skill filter to find players.',
          actionLabel: 'Reset Filters',
          onAction: () => setState(() {
            _filterSportId = null;
            _filterSkill = null;
          }),
        ),
      ];
    }

    return List.generate(filtered.length, (i) {
      final mate = filtered[i];
      final bg = switch (i % 3) {
        0 => SportBuddyColors.softOf(context),
        1 => SportBuddyColors.blueOf(context),
        _ => SportBuddyColors.cardOf(context),
      };
      final favSportItems = mate.favouriteSportIds
          .map((id) => state.sportById(id))
          .whereType<SportCategory>()
          .toList();

      return MotionEntrance(
        index: i,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: SportBuddyRadii.card,
          border: Border.all(color: SportBuddyColors.lineOf(context), width: 2),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: SportBuddyColors.cardOf(context),
                shape: BoxShape.circle,
                border: Border.all(
                  color: SportBuddyColors.inkOf(context),
                  width: 2,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                mate.initials,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mate.fullName,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 16,
                    ),
                  ),
                  if (favSportItems.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Wrap(
                      spacing: 8,
                      runSpacing: 2,
                      children: favSportItems
                          .map(
                            (s) => Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SportIcon(
                                  slug: s.slug,
                                  size: 13,
                                  color: SportBuddyColors.pinkTextOf(context),
                                  strokeWidth: 2.2,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  s.name,
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color: SportBuddyColors.pinkTextOf(
                                          context,
                                        ),
                                      ),
                                ),
                              ],
                            ),
                          )
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: 2),
                  Text(
                    '${mate.skillLevel} · ${mate.availability}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: SportBuddyColors.mutedOnPastelOf(context),
                    ),
                  ),
                  if (mate.location.isNotEmpty)
                    Text(
                      mate.location,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        color: SportBuddyColors.mutedOnPastelOf(context),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            NeoButton(
              label: 'Message',
              compact: true,
              onPressed: () => _messagePlayer(mate),
            ),
          ],
        ),
        ),
      );
    });
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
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
              ? Border.all(color: SportBuddyColors.lightInk, width: 2)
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
                  color: active
                      ? SportBuddyColors.lightInk
                      : SportBuddyColors.inkOf(context),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
