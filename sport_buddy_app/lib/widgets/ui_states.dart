import 'package:material_ui/material_ui.dart';

import '../theme/sport_buddy_theme.dart';
import 'neo_button.dart';

/// Shared empty state card following DESIGN.md §7.2 with crisp vector iconography.
class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: SportBuddyColors.cardOf(context),
        borderRadius: SportBuddyRadii.card,
        border: Border.all(color: SportBuddyColors.lineOf(context), width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: SportBuddyColors.softOf(context),
              shape: BoxShape.circle,
              border: Border.all(
                color: SportBuddyColors.lineOf(context),
                width: 2,
              ),
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: 30,
              color: SportBuddyColors.pinkTextOf(context),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 16),
            NeoButton(
              label: actionLabel!,
              compact: true,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}

/// Gentle pastel skeleton card pulsing between `--soft` and `--line`.
/// Holds a static tint when `MediaQuery.disableAnimations` is true.
class SkeletonCard extends StatefulWidget {
  const SkeletonCard({super.key, this.height = 96});

  final double height;

  @override
  State<SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<SkeletonCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _controller.stop();
      _controller.value = 0.0;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = SportBuddyColors.softOf(context);
    final peak = SportBuddyColors.lineOf(context);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_controller.value);
        final blockColor = Color.lerp(base, peak, t) ?? base;
        return Container(
          height: widget.height,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: SportBuddyColors.cardOf(context),
            borderRadius: SportBuddyRadii.card,
            border: Border.all(
              color: SportBuddyColors.lineOf(context),
              width: 2,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: blockColor,
                  borderRadius: SportBuddyRadii.highlight,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 14,
                      width: 160,
                      decoration: BoxDecoration(
                        color: blockColor,
                        borderRadius: SportBuddyRadii.pill,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 10,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: blockColor,
                        borderRadius: SportBuddyRadii.pill,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      height: 8,
                      width: 110,
                      decoration: BoxDecoration(
                        color: blockColor,
                        borderRadius: SportBuddyRadii.pill,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
