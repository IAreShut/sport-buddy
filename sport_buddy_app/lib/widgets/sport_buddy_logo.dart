import 'package:material_ui/material_ui.dart';

class SportBuddyLogo extends StatelessWidget {
  const SportBuddyLogo({
    super.key,
    this.size = 28,
    this.fullLockup = false,
    this.height,
  });

  const SportBuddyLogo.full({
    super.key,
    this.height = 68,
  }) : size = 28,
       fullLockup = true;

  final double size;
  final bool fullLockup;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (fullLockup) {
      final lockupHeight = height ?? 68;
      return Semantics(
        label: 'Sport Buddy',
        image: true,
        child: Image.asset(
          isDark
              ? 'assets/images/logo-dark.png'
              : 'assets/images/logo-light.png',
          height: lockupHeight,
          fit: BoxFit.contain,
          gaplessPlayback: true,
          filterQuality: FilterQuality.medium,
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          isDark
              ? 'assets/images/logo-mark-dark.png'
              : 'assets/images/logo-mark-light.png',
          height: size,
          fit: BoxFit.contain,
          gaplessPlayback: true,
          filterQuality: FilterQuality.medium,
          excludeFromSemantics: true,
        ),
        const SizedBox(width: 8),
        Text(
          'Sport Buddy',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
