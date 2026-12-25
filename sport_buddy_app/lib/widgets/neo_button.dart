import 'package:material_ui/material_ui.dart';

import '../theme/sport_buddy_theme.dart';

enum NeoButtonVariant { primary, secondary, outline }

class NeoButton extends StatefulWidget {
  const NeoButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = NeoButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.fullWidth = false,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final NeoButtonVariant variant;
  final IconData? icon;
  final bool loading;
  final bool fullWidth;
  final bool compact;

  @override
  State<NeoButton> createState() => _NeoButtonState();
}

class _NeoButtonState extends State<NeoButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.loading;
    final disableMotion = MediaQuery.of(context).disableAnimations;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color bg;
    final Color fg;
    final BorderSide border;
    final List<BoxShadow> shadow;

    switch (widget.variant) {
      case NeoButtonVariant.primary:
        bg = enabled ? SportBuddyColors.pink : SportBuddyColors.lineOf(context);
        fg = enabled
            ? SportBuddyColors.lightInk
            : SportBuddyColors.mutedOf(context);
        border = BorderSide(
          color: enabled
              ? SportBuddyColors.lightInk
              : SportBuddyColors.lineOf(context),
          width: 2,
        );
        shadow = enabled
            ? SportBuddyShadows.primaryButton(pressed: _pressed)
            : const [];
      case NeoButtonVariant.secondary:
        bg = enabled
            ? SportBuddyColors.blueOf(context)
            : SportBuddyColors.lineOf(context);
        fg = enabled
            ? SportBuddyColors.inkOf(context)
            : SportBuddyColors.mutedOf(context);
        border = BorderSide(
          color: enabled
              ? SportBuddyColors.inkOf(context)
              : SportBuddyColors.lineOf(context),
          width: 2,
        );
        shadow = enabled
            ? SportBuddyShadows.secondaryButton(pressed: _pressed)
            : const [];
      case NeoButtonVariant.outline:
        bg = SportBuddyColors.cardOf(context);
        fg = enabled
            ? SportBuddyColors.inkOf(context)
            : SportBuddyColors.mutedOf(context);
        border = BorderSide(
          color: isDark
              ? SportBuddyColors.darkLine
              : SportBuddyColors.lightControlLine,
          width: 2,
        );
        shadow = const [];
    }

    final translateY = (_pressed && enabled && !disableMotion) ? 3.0 : 0.0;
    final button = Listener(
      onPointerDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onPointerUp: enabled ? (_) => setState(() => _pressed = false) : null,
      onPointerCancel:
          enabled ? (_) => setState(() => _pressed = false) : null,
      child: _FocusableNeoShell(
        enabled: enabled,
        fullWidth: widget.fullWidth,
        compact: widget.compact,
        bg: bg,
        fg: fg,
        border: border,
        shadow: shadow,
        translateY: translateY,
        disableMotion: disableMotion,
        label: widget.label,
        icon: widget.icon,
        loading: widget.loading,
        onPressed: widget.onPressed,
      ),
    );

    if (widget.fullWidth) return SizedBox(width: double.infinity, child: button);
    return button;
  }
}

class _FocusableNeoShell extends StatefulWidget {
  const _FocusableNeoShell({
    required this.enabled,
    required this.fullWidth,
    required this.compact,
    required this.bg,
    required this.fg,
    required this.border,
    required this.shadow,
    required this.translateY,
    required this.disableMotion,
    required this.label,
    required this.icon,
    required this.loading,
    required this.onPressed,
  });

  final bool enabled;
  final bool fullWidth;
  final bool compact;
  final Color bg;
  final Color fg;
  final BorderSide border;
  final List<BoxShadow> shadow;
  final double translateY;
  final bool disableMotion;
  final String label;
  final IconData? icon;
  final bool loading;
  final VoidCallback? onPressed;

  @override
  State<_FocusableNeoShell> createState() => _FocusableNeoShellState();
}

class _FocusableNeoShellState extends State<_FocusableNeoShell> {
  bool _focused = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final activeHover = _hovered && widget.enabled && !widget.disableMotion;
    final activePress = widget.translateY > 0 && !widget.disableMotion;
    final scale = activePress ? 0.98 : 1.0;
    final duration = widget.disableMotion
        ? Duration.zero
        : SportBuddyMotion.press;

    final effectiveShadow = [
      ...widget.shadow,
      if (_focused && widget.enabled)
        const BoxShadow(
          color: SportBuddyColors.blueDark,
          offset: Offset.zero,
          blurRadius: 0,
          spreadRadius: 3,
        ),
    ];

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: scale,
        duration: duration,
        curve: SportBuddyMotion.spring,
        child: AnimatedContainer(
          duration: duration,
          curve: SportBuddyMotion.spring,
          transform: Matrix4.translationValues(0, widget.translateY, 0),
          constraints: BoxConstraints(
            minHeight: 48,
            minWidth: widget.fullWidth ? double.infinity : 48,
          ),
          decoration: BoxDecoration(
            color: widget.bg,
            borderRadius: SportBuddyRadii.pill,
            border: Border.fromBorderSide(widget.border),
            boxShadow: effectiveShadow,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: SportBuddyRadii.pill,
            child: InkWell(
              borderRadius: SportBuddyRadii.pill,
              onFocusChange: (value) => setState(() => _focused = value),
              onTap: widget.enabled ? widget.onPressed : null,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: widget.compact ? 16 : 22,
                  vertical: widget.compact ? 10 : 13,
                ),
                child: Row(
                  mainAxisSize:
                      widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.loading) ...[
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: widget.fg,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ] else if (widget.icon != null) ...[
                      AnimatedContainer(
                        duration: widget.disableMotion
                            ? Duration.zero
                            : SportBuddyMotion.snappy,
                        curve: SportBuddyMotion.spring,
                        transform: Matrix4.translationValues(
                          activeHover ? 2.0 : 0.0,
                          activeHover ? -0.5 : 0.0,
                          0,
                        ),
                        child: AnimatedScale(
                          scale: activeHover ? 1.08 : 1.0,
                          duration: widget.disableMotion
                              ? Duration.zero
                              : SportBuddyMotion.snappy,
                          curve: SportBuddyMotion.spring,
                          child: Icon(widget.icon, size: 18, color: widget.fg),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: Text(
                        widget.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: widget.fg,
                          fontSize: widget.compact ? 14 : 15,
                        ),
                      ),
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
