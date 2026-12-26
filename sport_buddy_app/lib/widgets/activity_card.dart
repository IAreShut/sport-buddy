import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/sport_buddy_theme.dart';
import 'capacity_bar.dart';
import 'neo_button.dart';
import 'sport_icon.dart';
import 'status_badge.dart';

/// Bold hero card for the top upcoming match on HomeTab (unfiltered view).
class FeaturedActivityCard extends StatefulWidget {
  const FeaturedActivityCard({
    super.key,
    required this.activity,
    required this.sport,
    required this.onTap,
  });

  final SportActivity activity;
  final SportCategory? sport;
  final VoidCallback onTap;

  @override
  State<FeaturedActivityCard> createState() => _FeaturedActivityCardState();
}

class _FeaturedActivityCardState extends State<FeaturedActivityCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final activity = widget.activity;
    final sport = widget.sport;
    final dayNum = DateFormat('d').format(activity.startsAt);
    final month = DateFormat('MMM').format(activity.startsAt).toUpperCase();
    final weekday = DateFormat('EEE').format(activity.startsAt).toUpperCase();
    final timeText = DateFormat('h:mm a').format(activity.startsAt);
    final pressDuration = SportBuddyMotion.resolve(
      context,
      SportBuddyMotion.press,
    );

    return Listener(
      onPointerDown: (_) => setState(() => _pressed = true),
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.985 : 1.0,
        duration: pressDuration,
        curve: SportBuddyMotion.spring,
        child: Container(
          decoration: BoxDecoration(
            color: SportBuddyColors.blueOf(context),
            borderRadius: SportBuddyRadii.card,
            border: Border.all(
              color: SportBuddyColors.inkOf(context),
              width: 2.5,
            ),
            boxShadow: SportBuddyShadows.featuredCard(context),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: SportBuddyRadii.card,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 56,
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: SportBuddyColors.cardOf(context),
                            borderRadius: SportBuddyRadii.highlight,
                            border: Border.all(
                              color: SportBuddyColors.inkOf(context),
                              width: 2,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                weekday,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      fontSize: 10,
                                      color: SportBuddyColors.pinkTextOf(
                                        context,
                                      ),
                                    ),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                dayNum,
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(height: 1.0),
                              ),
                              Text(
                                month,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      fontSize: 10,
                                      color: SportBuddyColors.mutedOf(context),
                                    ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: SportBuddyColors.cardOf(context),
                                      borderRadius: SportBuddyRadii.pill,
                                      border: Border.all(
                                        color: SportBuddyColors.inkOf(context),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SportIcon(
                                          slug: sport?.slug,
                                          size: 14,
                                          strokeWidth: 2.2,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          sport?.name ?? 'Sport',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  StatusBadge.forActivity(
                                    isFull: activity.isFull,
                                    isAlmostFull: activity.isAlmostFull,
                                    label: activity.badgeLabel,
                                    status: activity.effectiveStatus,
                                  ),
                                  if (activity.isJoinedByMe)
                                    const StatusBadge(
                                      label: 'Joined',
                                      tone: BadgeTone.pink,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                activity.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(fontSize: 20, height: 1.12),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$timeText · ${activity.location}',
                                maxLines: 2,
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
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${activity.joinedCount}/${activity.maxPlayers} players',
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: SportBuddyColors.inkOf(context),
                                    ),
                              ),
                              const SizedBox(height: 6),
                              CapacityBar(
                                joined: activity.joinedCount,
                                max: activity.maxPlayers,
                                isFull: activity.isFull,
                                isAlmostFull: activity.isAlmostFull,
                                onDarkPastel: true,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        NeoButton(
                          label: activity.isJoinedByMe || !activity.isJoinable
                              ? 'Details'
                              : 'Join Now',
                          compact: true,
                          icon: activity.isJoinedByMe || !activity.isJoinable
                              ? Icons.chevron_right_rounded
                              : Icons.arrow_forward_rounded,
                          onPressed: widget.onTap,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ActivityCard extends StatefulWidget {
  const ActivityCard({
    super.key,
    required this.activity,
    required this.sport,
    required this.index,
    required this.onTap,
  });

  final SportActivity activity;
  final SportCategory? sport;
  final int index;
  final VoidCallback onTap;

  @override
  State<ActivityCard> createState() => _ActivityCardState();
}

class _ActivityCardState extends State<ActivityCard> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final activity = widget.activity;
    final sport = widget.sport;
    final index = widget.index;
    final surface = switch (index % 3) {
      0 => SportBuddyColors.blueOf(context),
      1 => SportBuddyColors.softOf(context),
      _ => SportBuddyColors.cardOf(context),
    };
    final dateText = DateFormat('EEE, d MMM · h:mm a').format(activity.startsAt);
    final pressDuration = SportBuddyMotion.resolve(
      context,
      SportBuddyMotion.press,
    );
    final nudgeDuration = SportBuddyMotion.resolve(
      context,
      SportBuddyMotion.snappy,
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Listener(
        onPointerDown: (_) => setState(() => _pressed = true),
        onPointerUp: (_) => setState(() => _pressed = false),
        onPointerCancel: (_) => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.985 : 1.0,
          duration: pressDuration,
          curve: SportBuddyMotion.spring,
          child: Container(
            decoration: BoxDecoration(
              color: surface,
              borderRadius: SportBuddyRadii.card,
              border: Border.all(
                color: SportBuddyColors.lineOf(context),
                width: 2,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onTap,
                borderRadius: SportBuddyRadii.card,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: SportBuddyColors.cardOf(context),
                          borderRadius: SportBuddyRadii.highlight,
                          border: Border.all(
                            color: SportBuddyColors.lineOf(context),
                            width: 1.5,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: SportIcon(
                          slug: sport?.slug,
                          size: 26,
                          color: SportBuddyColors.inkOf(context),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              activity.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontSize: 16, height: 1.15),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$dateText · ${activity.location}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: SportBuddyColors.mutedOnPastelOf(
                                      context,
                                    ),
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                SizedBox(
                                  width: 68,
                                  child: CapacityBar(
                                    joined: activity.joinedCount,
                                    max: activity.maxPlayers,
                                    isFull: activity.isFull,
                                    isAlmostFull: activity.isAlmostFull,
                                    height: 6,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${activity.joinedCount}/${activity.maxPlayers}',
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color: SportBuddyColors.inkOf(context),
                                      ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                StatusBadge.forActivity(
                                  isFull: activity.isFull,
                                  isAlmostFull: activity.isAlmostFull,
                                  label: activity.badgeLabel,
                                  status: activity.effectiveStatus,
                                ),
                                if (activity.isJoinedByMe)
                                  const StatusBadge(
                                    label: 'Joined',
                                    tone: BadgeTone.info,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      AnimatedContainer(
                        duration: nudgeDuration,
                        curve: SportBuddyMotion.spring,
                        transform: Matrix4.translationValues(
                          _hovered ? 3.0 : 0.0,
                          0,
                          0,
                        ),
                        child: Icon(
                          Icons.chevron_right_rounded,
                          color: SportBuddyColors.inkOf(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
