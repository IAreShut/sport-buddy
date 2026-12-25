import 'package:material_ui/material_ui.dart';

import '../theme/sport_buddy_theme.dart';

class SportBuddyLogo extends StatelessWidget {
  const SportBuddyLogo({super.key, this.size = 30});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(
              center: Alignment(-0.3, -0.4),
              colors: [Colors.white, SportBuddyColors.pink],
              stops: [0.0, 0.35],
            ),
            border: Border.all(
              color: SportBuddyColors.pinkDark,
              width: 3,
            ),
          ),
        ),
        const SizedBox(width: 10),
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
