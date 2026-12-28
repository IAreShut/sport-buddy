import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/app_state.dart';
import '../../theme/sport_buddy_theme.dart';
import '../../widgets/activity_card.dart';
import '../../widgets/motion_entrance.dart';
import '../../widgets/neo_button.dart';
import '../../widgets/sport_chip.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/ui_states.dart';
import 'activity_detail_sheet.dart';
import 'host_activity_sheet.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openHostModal() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      sheetAnimationStyle: SportBuddyMotion.sheetStyle(context),
      builder: (_) => const HostActivitySheet(),
    );
  }

  Future<void> _openDetail(int activityId) async {
    await showModalBottomSheet<void>(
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
    final user = state.currentUser;
    final activities = state.filteredActivities;

    return RefreshIndicator(
      color: SportBuddyColors.pink,
      onRefresh: state.refreshAll,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: false,
                      child: Text(
                        (user?.location.isNotEmpty ?? false)
                            ? user!.location
                            : 'Malaysia',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Semantics(
                      header: true,
                      child: Text(
                        'Hi ${user?.firstName ?? "Player"}',
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              NeoButton(
                label: 'Host',
                icon: Icons.add_rounded,
                compact: true,
                onPressed: _openHostModal,
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (!state.isLive) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: StatusBadge(
                label: 'Demo Mode · ${state.sports.length} Sports Synced',
                tone: BadgeTone.info,
                icon: Icons.info_outline_rounded,
              ),
            ),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _searchCtrl,
            onChanged: state.setActivityQuery,
            decoration: InputDecoration(
              hintText: 'Search games or venues...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: state.activityQuery.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        _searchCtrl.clear();
                        state.setActivityQuery('');
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                SportChip(
                  label: 'All',
                  selected: state.selectedSportId == null,
                  onTap: () => state.selectSportFilter(null),
                ),
                const SizedBox(width: 8),
                ...state.sports.map(
                  (sport) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: SportChip(
                      sportSlug: sport.slug,
                      label: sport.name,
                      selected: state.selectedSportId == sport.id,
                      onTap: () => state.selectSportFilter(sport.id),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                state.showPastGames ? 'Past & Closed' : 'Upcoming Games',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(
                '${activities.length} ${activities.length == 1 ? "game" : "games"}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              SportChip(
                label: 'Upcoming',
                selected: !state.showPastGames,
                onTap: () => state.setShowPastGames(false),
              ),
              const SizedBox(width: 8),
              SportChip(
                label: 'Past / Closed',
                selected: state.showPastGames,
                onTap: () => state.setShowPastGames(true),
              ),
            ],
          ),
          if ((user?.favouriteSportIds.isNotEmpty ?? false) &&
              state.selectedSportId == null) ...[
            const SizedBox(height: 4),
            Text(
              'Recommended matches from your favourite sports appear first.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: SportBuddyColors.pinkTextOf(context),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (state.errorMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer,
                borderRadius: SportBuddyRadii.row,
                border: Border.all(
                  color: SportBuddyColors.errorLineOf(context),
                  width: 1.5,
                ),
              ),
              child: Text(
                state.errorMessage!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
          ],
          if (activities.isEmpty)
            EmptyStateCard(
              icon: Icons.search_off_rounded,
              title: !state.showPastGames &&
                      state.selectedSportId == null &&
                      state.activityQuery.trim().isEmpty
                  ? 'No upcoming games'
                  : 'No matching games',
              message: !state.showPastGames &&
                      state.selectedSportId == null &&
                      state.activityQuery.trim().isEmpty &&
                      state.pastGamesCount > 0
                  ? 'There are ${state.pastGamesCount} past or closed ${state.pastGamesCount == 1 ? "game" : "games"} in Past / Closed.'
                  : 'Try another sport filter or clear your search.',
              actionLabel: !state.showPastGames &&
                      state.selectedSportId == null &&
                      state.activityQuery.trim().isEmpty &&
                      state.pastGamesCount > 0
                  ? 'View Past / Closed'
                  : 'Reset Filters',
              onAction: () {
                if (!state.showPastGames &&
                    state.selectedSportId == null &&
                    state.activityQuery.trim().isEmpty &&
                    state.pastGamesCount > 0) {
                  state.setShowPastGames(true);
                  return;
                }
                _searchCtrl.clear();
                state.setActivityQuery('');
                if (state.selectedSportId != null) {
                  state.selectSportFilter(null);
                }
              },
            )
          else
            ...List.generate(
              activities.length,
              (i) {
                final showFeatured = i == 0 &&
                    activities[i].isUpcoming &&
                    !state.showPastGames &&
                    state.selectedSportId == null &&
                    state.activityQuery.trim().isEmpty;
                return Padding(
                  padding: EdgeInsets.only(bottom: showFeatured ? 16 : 12),
                  child: MotionEntrance(
                    index: i,
                    child: showFeatured
                        ? FeaturedActivityCard(
                            activity: activities[i],
                            sport: state.sportById(activities[i].sportId),
                            onTap: () => _openDetail(activities[i].id),
                          )
                        : ActivityCard(
                            activity: activities[i],
                            sport: state.sportById(activities[i].sportId),
                            index: i,
                            onTap: () => _openDetail(activities[i].id),
                          ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
