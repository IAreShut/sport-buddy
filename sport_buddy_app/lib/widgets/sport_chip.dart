import 'package:material_ui/material_ui.dart';

import '../theme/sport_buddy_theme.dart';
import 'sport_icon.dart';

class SportChip extends StatefulWidget {
  const SportChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.emoji,
    this.sportSlug,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? emoji;
  final String? sportSlug;

  @override
  State<SportChip> createState() => _SportChipState();
}

class _SportChipState extends State<SportChip> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bg = widget.selected
        ? SportBuddyColors.pink
        : SportBuddyColors.softOf(context);
    final border = widget.selected
        ? SportBuddyColors.lightInk
        : SportBuddyColors.controlLineOf(context);
    final fg = widget.selected
        ? SportBuddyColors.lightInk
        : SportBuddyColors.inkOf(context);
    final pressDuration = SportBuddyMotion.resolve(
      context,
      SportBuddyMotion.press,
    );
    final toggleDuration = SportBuddyMotion.resolve(
      context,
      SportBuddyMotion.snappy,
    );

    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.label,
      excludeSemantics: true,
      child: Listener(
        onPointerDown: (_) => setState(() => _pressed = true),
        onPointerUp: (_) => setState(() => _pressed = false),
        onPointerCancel: (_) => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.95 : 1.0,
          duration: pressDuration,
          curve: SportBuddyMotion.spring,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Center(
              widthFactor: 1.0,
              heightFactor: 1.0,
              child: AnimatedContainer(
                duration: toggleDuration,
                curve: SportBuddyMotion.spring,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: SportBuddyRadii.pill,
                  border: Border.all(color: border, width: 2),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: widget.onTap,
                    borderRadius: SportBuddyRadii.pill,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (widget.sportSlug != null &&
                              widget.sportSlug!.isNotEmpty) ...[
                            SportIcon(
                              slug: widget.sportSlug,
                              size: 16,
                              color: fg,
                              strokeWidth: 2.2,
                            ),
                            const SizedBox(width: 6),
                          ] else if (widget.emoji != null &&
                              widget.emoji!.isNotEmpty) ...[
                            Text(
                              widget.emoji!,
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            widget.label,
                            style: (widget.selected
                                    ? Theme.of(context).textTheme.labelSmall
                                    : Theme.of(context).textTheme.labelMedium)
                                ?.copyWith(
                                  fontSize: 14,
                                  height: 1.2,
                                  color: fg,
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
        ),
      ),
    );
  }
}
