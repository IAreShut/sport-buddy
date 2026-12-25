import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/sport_buddy_theme.dart';

/// Staggered GPU-safe entrance (translate + opacity only).
/// Renders immediately at rest when `MediaQuery.disableAnimations` is true.
class MotionEntrance extends StatefulWidget {
  const MotionEntrance({
    super.key,
    required this.child,
    this.index = 0,
    this.offsetY = 16,
    this.duration = SportBuddyMotion.reveal,
  });

  final Widget child;
  final int index;
  final double offsetY;
  final Duration duration;

  @override
  State<MotionEntrance> createState() => _MotionEntranceState();
}

class _MotionEntranceState extends State<MotionEntrance> {
  bool _visible = false;
  Timer? _timer;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    if (MediaQuery.of(context).disableAnimations) {
      _visible = true;
      return;
    }

    final clampedIndex = widget.index.clamp(0, 6);
    final delay = Duration(milliseconds: clampedIndex * 45);
    if (delay == Duration.zero) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _visible = true);
      });
    } else {
      _timer = Timer(delay, () {
        if (mounted) setState(() => _visible = true);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableMotion = MediaQuery.of(context).disableAnimations;
    final duration = disableMotion ? Duration.zero : widget.duration;
    final visible = disableMotion || _visible;

    return AnimatedOpacity(
      opacity: visible ? 1.0 : 0.0,
      duration: duration,
      curve: SportBuddyMotion.spring,
      child: AnimatedSlide(
        offset: visible ? Offset.zero : Offset(0, widget.offsetY / 100),
        duration: duration,
        curve: SportBuddyMotion.spring,
        child: widget.child,
      ),
    );
  }
}
