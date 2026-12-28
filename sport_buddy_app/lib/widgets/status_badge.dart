import 'package:material_ui/material_ui.dart';

import '../theme/sport_buddy_theme.dart';

enum BadgeTone { success, warning, error, info, pink }

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.tone,
    this.icon,
  });

  final String label;
  final BadgeTone tone;
  final IconData? icon;

  factory StatusBadge.forActivity({
    required bool isFull,
    required bool isAlmostFull,
    required String label,
    String? status,
  }) {
    final normalized = status?.toLowerCase() ?? label.toLowerCase();
    if (normalized == 'pending' || normalized == 'pending approval') {
      return StatusBadge(
        label: label,
        tone: BadgeTone.warning,
        icon: Icons.hourglass_top_rounded,
      );
    }
    if (normalized == 'rejected' || normalized == 'cancelled') {
      return StatusBadge(label: label, tone: BadgeTone.error);
    }
    if (normalized == 'completed' || normalized == 'ended') {
      return StatusBadge(label: label, tone: BadgeTone.info);
    }
    if (isFull) return StatusBadge(label: label, tone: BadgeTone.error);
    if (isAlmostFull) return StatusBadge(label: label, tone: BadgeTone.warning);
    return StatusBadge(label: label, tone: BadgeTone.success);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (Color bg, Color fg, Color border) = switch (tone) {
      BadgeTone.success => isDark
          ? (
              SportBuddyColors.successBgDark,
              SportBuddyColors.successInkDark,
              SportBuddyColors.successLineDark,
            )
          : (
              SportBuddyColors.successBgLight,
              SportBuddyColors.successInkLight,
              SportBuddyColors.successLineLight,
            ),
      BadgeTone.warning => isDark
          ? (
              SportBuddyColors.warningBgDark,
              SportBuddyColors.warningInkDark,
              SportBuddyColors.warningLineDark,
            )
          : (
              SportBuddyColors.warningBgLight,
              SportBuddyColors.warningInkLight,
              SportBuddyColors.warningLineLight,
            ),
      BadgeTone.error => isDark
          ? (
              SportBuddyColors.errorBgDark,
              SportBuddyColors.errorInkDark,
              SportBuddyColors.errorLineDark,
            )
          : (
              SportBuddyColors.errorBgLight,
              SportBuddyColors.errorInkLight,
              SportBuddyColors.errorLineLight,
            ),
      BadgeTone.info => isDark
          ? (
              SportBuddyColors.infoBgDark,
              SportBuddyColors.infoInkDark,
              SportBuddyColors.infoLineDark,
            )
          : (
              SportBuddyColors.infoBgLight,
              SportBuddyColors.infoInkLight,
              SportBuddyColors.infoLineLight,
            ),
      BadgeTone.pink => (
          SportBuddyColors.pink,
          SportBuddyColors.lightInk,
          SportBuddyColors.lightInk,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: SportBuddyRadii.pill,
        border: Border.all(color: border, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}
