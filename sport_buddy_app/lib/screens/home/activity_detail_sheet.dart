import 'package:flutter_map/flutter_map.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../../theme/sport_buddy_theme.dart';
import '../../widgets/capacity_bar.dart';
import '../../widgets/neo_button.dart';
import '../../widgets/sport_icon.dart';
import '../../widgets/status_badge.dart';
import '../explore/upload_photo_sheet.dart';

class ActivityDetailSheet extends StatefulWidget {
  const ActivityDetailSheet({super.key, required this.activityId});

  final int activityId;

  @override
  State<ActivityDetailSheet> createState() => _ActivityDetailSheetState();
}

class _ActivityDetailSheetState extends State<ActivityDetailSheet> {
  final _commentCtrl = TextEditingController();
  bool _sendingComment = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AppState>().loadComments(widget.activityId);
    });
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendComment() async {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() => _sendingComment = true);
    final state = context.read<AppState>();
    final ok = await state.postComment(widget.activityId, text);
    if (!mounted) return;
    setState(() => _sendingComment = false);
    if (ok) {
      if (_commentCtrl.text.trim() == text) {
        _commentCtrl.clear();
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            state.errorMessage ?? 'Could not post comment. Please try again.',
          ),
        ),
      );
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

  Future<void> _openUploadPhoto(SportActivity activity) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      sheetAnimationStyle: SportBuddyMotion.sheetStyle(context),
      builder: (_) => UploadPhotoSheet(initialActivityId: activity.id),
    );
  }

  Future<void> _confirmCancel(SportActivity activity) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel Activity?'),
        content: const Text(
          'Players who joined will no longer see this as an open game. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep Game'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Cancel Activity'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final state = context.read<AppState>();
    final ok = await state.cancelActivity(activity);
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Activity cancelled.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            state.errorMessage ?? 'Could not cancel activity.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final activity = state.activities
        .where((a) => a.id == widget.activityId)
        .firstOrNull;
    if (activity == null) {
      return Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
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
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'This activity is no longer available.',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              NeoButton(
                label: 'Close',
                fullWidth: true,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      );
    }
    final sport = state.sportById(activity.sportId);
    final comments = state.commentsFor(activity.id);
    final dateText = DateFormat(
      'EEEE, d MMM · h:mm a',
    ).format(activity.startsAt);
    final isHost = activity.createdBy == state.currentUser?.id;
    final canJoin =
        !isHost && activity.isUpcoming && (activity.isJoinedByMe || activity.isJoinable);
    final hasCoords = activity.latitude != null && activity.longitude != null;
    final maxSheetHeight = MediaQuery.of(context).size.height * 0.9;

    return Container(
      constraints: BoxConstraints(maxHeight: maxSheetHeight),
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
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  20,
                  14,
                  20,
                  20 + MediaQuery.of(context).viewInsets.bottom,
                ),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      StatusBadge.forActivity(
                        isFull: activity.isFull,
                        isAlmostFull: activity.isAlmostFull,
                        label: activity.badgeLabel,
                        status: activity.effectiveStatus,
                      ),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.of(context).pop(),
                        style: IconButton.styleFrom(
                          backgroundColor: SportBuddyColors.softOf(context),
                          side: BorderSide(
                            color: SportBuddyColors.lineOf(context),
                            width: 2,
                          ),
                        ),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: SportBuddyColors.softOf(context),
                          borderRadius: SportBuddyRadii.highlight,
                          border: Border.all(
                            color: SportBuddyColors.lineOf(context),
                            width: 2,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: SportIcon(
                          slug: sport?.slug,
                          size: 24,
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
                              style: Theme.of(context).textTheme.headlineLarge
                                  ?.copyWith(fontSize: 23),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Hosted by ${isHost ? "You" : activity.hostName} · ${sport?.name ?? "Sport"}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: SportBuddyColors.blueOf(context),
                      borderRadius: SportBuddyRadii.card,
                      border: Border.all(
                        color: SportBuddyColors.inkOf(context),
                        width: 2,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_rounded,
                              size: 16,
                              color: SportBuddyColors.inkOf(context),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                dateText,
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 18,
                              color: SportBuddyColors.inkOf(context),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                activity.location,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: SportBuddyColors.inkOf(context),
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (hasCoords) ...[
                    ClipRRect(
                      borderRadius: SportBuddyRadii.card,
                      child: SizedBox(
                        height: 140,
                        child: Stack(
                          children: [
                            FlutterMap(
                              options: MapOptions(
                                initialCenter: LatLng(
                                  activity.latitude!,
                                  activity.longitude!,
                                ),
                                initialZoom: 14,
                                interactionOptions: const InteractionOptions(
                                  flags: InteractiveFlag.none,
                                ),
                              ),
                              children: [
                                TileLayer(
                                  urlTemplate:
                                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                  userAgentPackageName:
                                      'my.uitm.sportbuddy.app',
                                ),
                                MarkerLayer(
                                  markers: [
                                    Marker(
                                      point: LatLng(
                                        activity.latitude!,
                                        activity.longitude!,
                                      ),
                                      width: 40,
                                      height: 40,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: SportBuddyColors.pink,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: SportBuddyColors.inkOf(
                                              context,
                                            ),
                                            width: 2.5,
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: SportIcon(
                                          slug: sport?.slug,
                                          size: 20,
                                          color: SportBuddyColors.lightInk,
                                          strokeWidth: 2.2,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Positioned(
                              right: 8,
                              bottom: 8,
                              child: Semantics(
                                button: true,
                                label: 'Open Google Maps directions',
                                excludeSemantics: true,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: SportBuddyColors.cardOf(context),
                                    borderRadius: SportBuddyRadii.pill,
                                    border: Border.all(
                                      color: SportBuddyColors.inkOf(context),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: () => _openDirections(activity),
                                      borderRadius: SportBuddyRadii.pill,
                                      child: Container(
                                        constraints: const BoxConstraints(
                                          minHeight: 48,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          'Open Google Maps',
                                          style: Theme.of(
                                            context,
                                          ).textTheme.labelSmall,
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
                    const SizedBox(height: 14),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: SportBuddyColors.bgOf(context),
                        borderRadius: SportBuddyRadii.row,
                        border: Border.all(
                          color: SportBuddyColors.lineOf(context),
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.location_searching_rounded,
                            size: 18,
                            color: SportBuddyColors.mutedOf(context),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Unpinned venue. Search location in Google Maps.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                          TextButton(
                            onPressed: () => _openDirections(activity),
                            child: const Text('Maps'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  if (activity.description.isNotEmpty) ...[
                    Text(
                      'About this game',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      activity.description,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 14),
                  ],
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Players Joined',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 17,
                        ),
                      ),
                      Text(
                        '${activity.joinedCount} / ${activity.maxPlayers}',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  CapacityBar(
                    joined: activity.joinedCount,
                    max: activity.maxPlayers,
                    isFull: activity.isFull,
                    isAlmostFull: activity.isAlmostFull,
                    height: 10,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      StatusBadge(
                        label: '${isHost ? "You" : activity.hostName} (Host)',
                        tone: BadgeTone.pink,
                      ),
                      if (activity.isJoinedByMe && !isHost)
                        const StatusBadge(label: 'You', tone: BadgeTone.info),
                      if (activity.isUpcoming && activity.spotsLeft > 0)
                        StatusBadge(
                          label: '${activity.spotsLeft} open',
                          tone: BadgeTone.success,
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (isHost) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: activity.isRejected
                            ? SportBuddyColors.errorBgOf(context)
                            : activity.isPending
                                ? SportBuddyColors.warningBgOf(context)
                                : SportBuddyColors.softOf(context),
                        borderRadius: SportBuddyRadii.row,
                        border: Border.all(
                          color: activity.isRejected
                              ? SportBuddyColors.errorLineOf(context)
                              : activity.isPending
                                  ? SportBuddyColors.warningLineOf(context)
                                  : SportBuddyColors.lineOf(context),
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            activity.isRejected
                                ? Icons.block_outlined
                                : activity.isPending
                                    ? Icons.hourglass_top_rounded
                                    : Icons.verified_outlined,
                            size: 18,
                            color: activity.isRejected
                                ? SportBuddyColors.errorInkOf(context)
                                : activity.isPending
                                    ? SportBuddyColors.warningInkOf(context)
                                    : SportBuddyColors.pinkTextOf(context),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              activity.isRejected
                                  ? 'Rejected by Admin. Only you can see this activity.'
                                  : activity.isPending
                                      ? 'Waiting for Admin approval. Players can join once approved.'
                                      : activity.isUpcoming
                                          ? "You're hosting this game"
                                          : 'This hosted game is ${activity.effectiveStatus}',
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: activity.isRejected
                                        ? SportBuddyColors.errorInkOf(context)
                                        : activity.isPending
                                            ? SportBuddyColors.warningInkOf(
                                                context,
                                              )
                                            : SportBuddyColors.inkOf(context),
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        if (activity.isUpcoming || activity.isPending) ...[
                          Expanded(
                            child: NeoButton(
                              label: 'Cancel Activity',
                              icon: Icons.cancel_outlined,
                              variant: NeoButtonVariant.outline,
                              loading: state.busy,
                              fullWidth: true,
                              onPressed: () => _confirmCancel(activity),
                            ),
                          ),
                          if (activity.isActive) const SizedBox(width: 10),
                        ],
                        if (activity.isActive)
                          NeoButton(
                            label: 'Photo',
                            icon: Icons.add_a_photo_outlined,
                            variant: NeoButtonVariant.secondary,
                            compact: true,
                            onPressed: () => _openUploadPhoto(activity),
                          ),
                      ],
                    ),
                  ] else
                    Row(
                      children: [
                        Expanded(
                          child: NeoButton(
                            label: !activity.isUpcoming
                                ? activity.badgeLabel
                                : activity.isJoinedByMe
                                    ? 'Leave Activity'
                                    : activity.isFull
                                        ? 'Full'
                                        : 'Join Activity',
                            icon: !activity.isUpcoming
                                ? Icons.block_outlined
                                : activity.isJoinedByMe
                                    ? Icons.exit_to_app_rounded
                                    : Icons.check_circle_outline_rounded,
                            loading: state.busy,
                            fullWidth: true,
                            onPressed: canJoin
                                ? () async {
                                    final ok = await state.toggleJoinActivity(
                                      activity,
                                    );
                                    if (!ok && context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            state.errorMessage ??
                                                'Could not update signup.',
                                          ),
                                        ),
                                      );
                                    }
                                  }
                                : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        NeoButton(
                          label: 'Photo',
                          icon: Icons.add_a_photo_outlined,
                          variant: NeoButtonVariant.secondary,
                          compact: true,
                          onPressed: () => _openUploadPhoto(activity),
                        ),
                      ],
                    ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Comments',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 17,
                        ),
                      ),
                      Text(
                        '${comments.length}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (state.isLoadingComments(activity.id) && comments.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: SportBuddyColors.pink,
                          strokeWidth: 2.5,
                        ),
                      ),
                    )
                  else if (comments.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'No comments yet. Say hello to players joining this game.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    )
                  else
                    ...comments.map(
                      (c) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: c.userId == state.currentUser?.id
                              ? SportBuddyColors.softOf(context)
                              : SportBuddyColors.bgOf(context),
                          borderRadius: SportBuddyRadii.row,
                          border: Border.all(
                            color: SportBuddyColors.lineOf(context),
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    c.authorName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.labelSmall,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  DateFormat('h:mm a').format(c.createdAt),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              c.body,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: SportBuddyColors.inkOf(context),
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _commentCtrl,
                          maxLength: 500,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendComment(),
                          decoration: const InputDecoration(
                            hintText: 'Write a comment...',
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      NeoButton(
                        label: 'Send',
                        compact: true,
                        loading: _sendingComment,
                        onPressed: _sendComment,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
