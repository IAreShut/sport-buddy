import 'package:material_ui/material_ui.dart';

import '../theme/sport_buddy_theme.dart';

/// Compact neo-brutalist capacity bar showing filled activity slots.
class CapacityBar extends StatelessWidget {
  const CapacityBar({
    super.key,
    required this.joined,
    required this.max,
    required this.isFull,
    required this.isAlmostFull,
    this.height = 8,
    this.onDarkPastel = false,
  });

  final int joined;
  final int max;
  final bool isFull;
  final bool isAlmostFull;
  final double height;
  final bool onDarkPastel;

  @override
  Widget build(BuildContext context) {
    final ratio = max <= 0 ? 1.0 : (joined / max).clamp(0.0, 1.0);
    final fillColor = isFull
        ? SportBuddyColors.errorLineOf(context)
        : isAlmostFull
            ? SportBuddyColors.warningLineOf(context)
            : SportBuddyColors.successLineOf(context);
    final duration = SportBuddyMotion.resolve(
      context,
      SportBuddyMotion.standard,
    );

    return Semantics(
      label: '$joined of $max players joined',
      excludeSemantics: true,
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: SportBuddyColors.cardOf(context),
          borderRadius: SportBuddyRadii.pill,
          border: Border.all(
            color: onDarkPastel
                ? SportBuddyColors.inkOf(context)
                : SportBuddyColors.controlLineOf(context),
            width: 1.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        alignment: Alignment.centerLeft,
        child: AnimatedFractionallySizedBox(
          duration: duration,
          curve: SportBuddyMotion.spring,
          widthFactor: ratio,
          heightFactor: 1.0,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: SportBuddyRadii.pill,
            ),
          ),
        ),
      ),
    );
  }
}
