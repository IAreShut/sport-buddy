import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../theme/sport_buddy_theme.dart';
import '../../widgets/neo_button.dart';
import '../../widgets/sport_icon.dart';
import '../../widgets/status_badge.dart';

class CourtPreviewCard extends StatelessWidget {
  const CourtPreviewCard({
    super.key,
    required this.venue,
    required this.sport,
    required this.distanceText,
    required this.onHostHere,
    required this.onDirections,
  });

  final VenuePreset venue;
  final SportCategory? sport;
  final String? distanceText;
  final VoidCallback onHostHere;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) {
    return Container(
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
            children: [
              if (sport != null) _SportPill(sport: sport!),
              if (distanceText != null)
                StatusBadge(
                  label: '$distanceText away',
                  tone: BadgeTone.info,
                  icon: Icons.near_me_outlined,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            venue.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontSize: 17,
            ),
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
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: NeoButton(
                  label: 'Host Here',
                  icon: Icons.add_circle_outline_rounded,
                  compact: true,
                  fullWidth: true,
                  onPressed: onHostHere,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: NeoButton(
                  label: 'Directions',
                  variant: NeoButtonVariant.secondary,
                  icon: Icons.directions_outlined,
                  compact: true,
                  fullWidth: true,
                  onPressed: onDirections,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ActivityPreviewCard extends StatelessWidget {
  const ActivityPreviewCard({
    super.key,
    required this.activity,
    required this.sport,
    required this.distanceText,
    required this.onViewDetail,
    required this.onDirections,
  });

  final SportActivity activity;
  final SportCategory? sport;
  final String? distanceText;
  final VoidCallback onViewDetail;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) {
    return Container(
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
            children: [
              if (sport != null) _SportPill(sport: sport!),
              StatusBadge.forActivity(
                isFull: activity.isFull,
                isAlmostFull: activity.isAlmostFull,
                label: activity.badgeLabel,
                status: activity.status,
              ),
              if (distanceText != null)
                StatusBadge(
                  label: distanceText!,
                  tone: BadgeTone.info,
                  icon: Icons.near_me_outlined,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            activity.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            activity.location,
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
                  fullWidth: true,
                  onPressed: onViewDetail,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: NeoButton(
                  label: 'Get Directions',
                  variant: NeoButtonVariant.secondary,
                  icon: Icons.directions_outlined,
                  compact: true,
                  fullWidth: true,
                  onPressed: onDirections,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SportPill extends StatelessWidget {
  const _SportPill({required this.sport});

  final SportCategory sport;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
            slug: sport.slug,
            size: 13,
            color: SportBuddyColors.lightInk,
            strokeWidth: 2.2,
          ),
          const SizedBox(width: 5),
          Text(
            sport.name,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: SportBuddyColors.lightInk,
            ),
          ),
        ],
      ),
    );
  }
}
