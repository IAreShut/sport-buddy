import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../../theme/sport_buddy_theme.dart';
import '../../widgets/motion_entrance.dart';
import '../../widgets/sport_icon.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/ui_states.dart';

class PhotoFeedSection extends StatelessWidget {
  const PhotoFeedSection({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final photos = state.photos;
    if (photos.isEmpty) {
      return const EmptyStateCard(
        icon: Icons.photo_camera_outlined,
        title: 'No photos yet',
        message: 'Upload a highlight from your next game to start the feed.',
      );
    }

    return Column(
      children: List.generate(photos.length, (i) {
        final photo = photos[i];
        final sport = state.sportById(photo.sportId);
        final isMine = photo.userId == state.currentUser?.id;
        final isOwnPending = photo.isPending && isMine;
        final isRejected = photo.isRejected;

        final (String badgeLabel, BadgeTone badgeTone) = isRejected
            ? ('Rejected', BadgeTone.error)
            : photo.isPending
                ? ('Pending Moderation', BadgeTone.warning)
                : ('Approved', BadgeTone.success);

        final borderColor = isRejected
            ? SportBuddyColors.errorLineOf(context)
            : isOwnPending
                ? SportBuddyColors.warningLineOf(context)
                : SportBuddyColors.lineOf(context);

        return MotionEntrance(
          index: i,
          child: Container(
            margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: SportBuddyColors.cardOf(context),
            borderRadius: SportBuddyRadii.card,
            border: Border.all(
              color: borderColor,
              width: (isOwnPending || isRejected) ? 2.5 : 2,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 170,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _PhotoPreview(photo: photo, sport: sport),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: StatusBadge(label: badgeLabel, tone: badgeTone),
                    ),
                  ],
                ),
              ),
              if (isOwnPending || isRejected)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  color: isRejected
                      ? SportBuddyColors.errorBgOf(context)
                      : SportBuddyColors.warningBgOf(context),
                  child: Row(
                    children: [
                      Icon(
                        isRejected
                            ? Icons.block_outlined
                            : Icons.visibility_off_outlined,
                        size: 14,
                        color: isRejected
                            ? SportBuddyColors.errorInkOf(context)
                            : SportBuddyColors.warningInkOf(context),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          isRejected
                              ? 'Not approved by Admin for the public feed'
                              : 'Only visible to you until Admin approves',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: isRejected
                                    ? SportBuddyColors.errorInkOf(context)
                                    : SportBuddyColors.warningInkOf(context),
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${photo.uploaderName}${(isOwnPending || (isRejected && isMine)) ? " (You)" : ""}',
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SportIcon(
                              slug: sport?.slug,
                              size: 14,
                              color: SportBuddyColors.mutedOf(context),
                              strokeWidth: 2.2,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              sport?.name ?? 'Sport',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: SportBuddyColors.mutedOf(context),
                                  ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      photo.caption,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: SportBuddyColors.inkOf(context),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${photo.activityTitle ?? "Community Game"} · ${DateFormat("d MMM, h:mm a").format(photo.createdAt)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (photo.isSessionOnly) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Session preview only (over 200 KB in Demo Mode).',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: SportBuddyColors.infoInkOf(context),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        );
      }),
    );
  }
}

class _PhotoPreview extends StatelessWidget {
  const _PhotoPreview({required this.photo, required this.sport});

  final ActivityPhoto photo;
  final SportCategory? sport;

  @override
  Widget build(BuildContext context) {
    if (photo.memoryBytes != null) {
      return Image.memory(photo.memoryBytes!, fit: BoxFit.cover);
    }
    if (photo.imageUrl != null && photo.imageUrl!.isNotEmpty) {
      return Image.network(
        photo.imageUrl!,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Container(
            color: SportBuddyColors.softOf(context),
            alignment: Alignment.center,
            child: const CircularProgressIndicator(
              color: SportBuddyColors.pink,
              strokeWidth: 2.5,
            ),
          );
        },
        errorBuilder: (_, _, _) => _fallback(context),
      );
    }
    return _fallback(context);
  }

  Widget _fallback(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            SportBuddyColors.softOf(context),
            SportBuddyColors.blueOf(context),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SportIcon(
            slug: sport?.slug,
            size: 44,
            color: SportBuddyColors.inkOf(context),
            strokeWidth: 2.2,
          ),
          const SizedBox(height: 6),
          Text(
            photo.activityTitle ?? 'Game Highlight',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
