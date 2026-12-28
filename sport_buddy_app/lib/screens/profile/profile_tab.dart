import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/app_state.dart';
import '../../theme/sport_buddy_theme.dart';
import '../../widgets/motion_entrance.dart';
import '../../widgets/neo_button.dart';
import '../../widgets/sport_chip.dart';
import '../../widgets/sport_icon.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/ui_states.dart';
import '../home/activity_detail_sheet.dart';
import 'edit_profile_sheet.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  Future<void> _openEdit(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      sheetAnimationStyle: SportBuddyMotion.sheetStyle(context),
      builder: (_) => const EditProfileSheet(),
    );
  }

  Future<void> _openDetail(BuildContext context, int activityId) async {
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
    if (user == null) return const SizedBox.shrink();
    final hosted = state.myHostedActivities;
    final joined = state.myJoinedActivities;
    final myPhotosCount =
        state.photos.where((p) => p.userId == user.id).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 36),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Semantics(
              header: true,
              child: Text(
                'Profile',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
            ),
            NeoButton(
              label: 'Edit',
              icon: Icons.edit_outlined,
              variant: NeoButtonVariant.secondary,
              compact: true,
              onPressed: () => _openEdit(context),
            ),
          ],
        ),
        const SizedBox(height: 14),
        MotionEntrance(
          index: 0,
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: SportBuddyColors.softOf(context),
              borderRadius: SportBuddyRadii.card,
              border: Border.all(
                color: SportBuddyColors.inkOf(context),
                width: 2.5,
              ),
              boxShadow: SportBuddyShadows.featuredCard(context),
            ),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: SportBuddyColors.pink,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: SportBuddyColors.inkOf(context),
                    width: 2.5,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  user.initials,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: SportBuddyColors.lightInk,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.fullName,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${user.skillLevel} · ${user.availability}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: SportBuddyColors.inkOf(context),
                      ),
                    ),
                    if (user.location.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        user.location,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: SportBuddyColors.mutedOnPastelOf(context),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        ),
        const SizedBox(height: 14),
        MotionEntrance(
          index: 1,
          child: Row(
            children: [
              Expanded(
                child: _ProfileStatTile(
                  value: '${joined.length}',
                  label: 'Joined',
                  surface: SportBuddyColors.blueOf(context),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ProfileStatTile(
                  value: '${user.favouriteSportIds.length}',
                  label: 'Sports',
                  surface: SportBuddyColors.cardOf(context),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ProfileStatTile(
                  value: '$myPhotosCount',
                  label: 'Photos',
                  surface: SportBuddyColors.softOf(context),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        MotionEntrance(
          index: 2,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: SportBuddyColors.cardOf(context),
              borderRadius: SportBuddyRadii.card,
              border: Border.all(
                color: SportBuddyColors.lineOf(context),
                width: 2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Favourite Sports',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      'Tap to toggle',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: state.sports
                      .map(
                        (sport) => SportChip(
                          sportSlug: sport.slug,
                          label: sport.name,
                          selected: user.favouriteSportIds.contains(sport.id),
                          onTap: () async {
                            final ok = await state.toggleFavouriteSport(sport.id);
                            if (!ok && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    state.errorMessage ??
                                        'Could not update favourite sport.',
                                  ),
                                ),
                              );
                            }
                          },
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'My Hosted Activities (${hosted.length})',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
        ),
        const SizedBox(height: 10),
        if (hosted.isEmpty)
          const EmptyStateCard(
            icon: Icons.campaign_outlined,
            title: 'No hosted games yet',
            message: 'Tap Host on Home to submit a game for Admin approval.',
          )
        else
          ...hosted.map((a) {
            final sport = state.sportById(a.sportId);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                decoration: BoxDecoration(
                  color: SportBuddyColors.softOf(context),
                  borderRadius: SportBuddyRadii.row,
                  border: Border.all(
                    color: SportBuddyColors.lineOf(context),
                    width: 2,
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _openDetail(context, a.id),
                    borderRadius: SportBuddyRadii.row,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          SportIcon(
                            slug: sport?.slug,
                            size: 24,
                            color: SportBuddyColors.inkOf(context),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  a.title,
                                  style: Theme.of(context).textTheme.labelMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                Text(
                                  '${DateFormat("EEE, d MMM · h:mm a").format(a.startsAt)} · ${a.location}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: SportBuddyColors.mutedOnPastelOf(
                                          context,
                                        ),
                                      ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          StatusBadge.forActivity(
                            isFull: a.isFull,
                            isAlmostFull: a.isAlmostFull,
                            label: a.badgeLabel,
                            status: a.effectiveStatus,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        const SizedBox(height: 18),
        Text(
          'My Joined Activities (${joined.length})',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
        ),
        const SizedBox(height: 10),
        if (joined.isEmpty)
          EmptyStateCard(
            icon: Icons.event_available_outlined,
            title: 'No joined games yet',
            message: 'Browse upcoming matches on Home and reserve a spot.',
            actionLabel: 'Browse Games',
            onAction: () => state.setNavIndex(0),
          )
        else
          ...joined.map((a) {
            final sport = state.sportById(a.sportId);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                decoration: BoxDecoration(
                  color: SportBuddyColors.blueOf(context),
                  borderRadius: SportBuddyRadii.row,
                  border: Border.all(
                    color: SportBuddyColors.lineOf(context),
                    width: 2,
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _openDetail(context, a.id),
                    borderRadius: SportBuddyRadii.row,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          SportIcon(
                            slug: sport?.slug,
                            size: 24,
                            color: SportBuddyColors.inkOf(context),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  a.title,
                                  style: Theme.of(context).textTheme.labelMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                Text(
                                  '${DateFormat("EEE, d MMM · h:mm a").format(a.startsAt)} · ${a.location}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: SportBuddyColors.mutedOnPastelOf(
                                          context,
                                        ),
                                      ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          a.isActive
                              ? const StatusBadge(
                                  label: 'Joined',
                                  tone: BadgeTone.success,
                                )
                              : StatusBadge.forActivity(
                                  isFull: a.isFull,
                                  isAlmostFull: a.isAlmostFull,
                                  label: a.badgeLabel,
                                  status: a.status,
                                ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: SportBuddyColors.cardOf(context),
            borderRadius: SportBuddyRadii.row,
            border: Border.all(
              color: SportBuddyColors.lineOf(context),
              width: 2,
            ),
          ),
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: Icon(
              state.isDarkMode
                  ? Icons.dark_mode_rounded
                  : Icons.light_mode_rounded,
              color: SportBuddyColors.inkOf(context),
            ),
            title: const Text('Dark Mode'),
            value: state.isDarkMode,
            onChanged: (_) => state.toggleThemeMode(),
          ),
        ),
        if (!state.isLive) ...[
          const SizedBox(height: 10),
          NeoButton(
            label: 'Reset Demo Data',
            variant: NeoButtonVariant.outline,
            icon: Icons.refresh_rounded,
            fullWidth: true,
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: const Text('Reset Demo Data?'),
                  content: const Text(
                    'This restores all demo users, games, comments, photos, and messages to their starting state and logs you out.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: Theme.of(dialogContext).colorScheme.error,
                      ),
                      onPressed: () => Navigator.of(dialogContext).pop(true),
                      child: const Text('Reset Data'),
                    ),
                  ],
                ),
              );
              if (confirmed != true) return;
              await state.resetDemoData();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Demo data reset.')),
                );
              }
            },
          ),
        ],
        const SizedBox(height: 10),
        NeoButton(
          label: 'Log Out',
          variant: NeoButtonVariant.outline,
          icon: Icons.logout_rounded,
          fullWidth: true,
          onPressed: state.signOut,
        ),
      ],
    );
  }
}

class _ProfileStatTile extends StatelessWidget {
  const _ProfileStatTile({
    required this.value,
    required this.label,
    required this.surface,
  });

  final String value;
  final String label;
  final Color surface;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: SportBuddyRadii.row,
        border: Border.all(color: SportBuddyColors.lineOf(context), width: 2),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: SportBuddyColors.mutedOnPastelOf(context),
            ),
          ),
        ],
      ),
    );
  }
}
