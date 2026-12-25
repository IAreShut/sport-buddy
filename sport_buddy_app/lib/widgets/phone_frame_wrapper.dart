import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';
import '../theme/sport_buddy_theme.dart';

class PhoneFrameWrapper extends StatelessWidget {
  const PhoneFrameWrapper({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useFrame = constraints.maxWidth >= 520;
        if (!useFrame) return child;

        final backdrop = SportBuddyColors.phoneBackdropOf(context);
        final available = math.max(0.0, constraints.maxHeight - 36);
        final maxHeight = math.min(900.0, available);

        return ColoredBox(
          color: backdrop,
          child: Center(
            child: Container(
              width: AppConfig.desktopPhoneMaxWidth,
              height: maxHeight,
              decoration: BoxDecoration(
                color: SportBuddyColors.bgOf(context),
                borderRadius: SportBuddyRadii.frame,
                boxShadow: SportBuddyShadows.phoneFrame(context),
              ),
              foregroundDecoration: BoxDecoration(
                borderRadius: SportBuddyRadii.frame,
                border: Border.all(
                  color: SportBuddyColors.inkOf(context),
                  width: 3,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: ClipRRect(
                borderRadius: SportBuddyRadii.frame,
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}
