import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/app_state.dart';
import '../theme/sport_buddy_theme.dart';
import 'chats/chats_tab.dart';
import 'explore/explore_tab.dart';
import 'home/home_tab.dart';
import 'map/map_tab.dart';
import 'profile/profile_tab.dart';

class UserShell extends StatelessWidget {
  const UserShell({super.key});

  static const _tabs = [
    (label: 'Home', icon: Icons.home_outlined, activeIcon: Icons.home_rounded),
    (
      label: 'Explore',
      icon: Icons.groups_outlined,
      activeIcon: Icons.groups_rounded,
    ),
    (label: 'Map', icon: Icons.map_outlined, activeIcon: Icons.map_rounded),
    (
      label: 'Chats',
      icon: Icons.chat_bubble_outline_rounded,
      activeIcon: Icons.chat_bubble_rounded,
    ),
    (
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final activeIndex = state.selectedNavIndex;

    final navDuration = SportBuddyMotion.resolve(
      context,
      SportBuddyMotion.snappy,
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: _AnimatedTabStack(
          index: activeIndex,
          children: const [
            HomeTab(),
            ExploreTab(),
            MapTab(),
            ChatsTab(),
            ProfileTab(),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          decoration: BoxDecoration(
            color: SportBuddyColors.cardOf(context),
            border: Border(
              top: BorderSide(
                color: SportBuddyColors.lineOf(context),
                width: 2,
              ),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_tabs.length, (i) {
              final tab = _tabs[i];
              final selected = i == activeIndex;
              final fg = selected
                  ? SportBuddyColors.pinkTextOf(context)
                  : SportBuddyColors.mutedOf(context);

              return Expanded(
                child: Semantics(
                  button: true,
                  selected: selected,
                  label: tab.label,
                  excludeSemantics: true,
                  child: InkWell(
                    onTap: () => state.setNavIndex(i),
                    borderRadius: SportBuddyRadii.pill,
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 54),
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedContainer(
                            duration: navDuration,
                            curve: SportBuddyMotion.spring,
                            padding: EdgeInsets.symmetric(
                              horizontal: selected ? 14 : 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? SportBuddyColors.softOf(context)
                                  : Colors.transparent,
                              borderRadius: SportBuddyRadii.pill,
                            ),
                            child: AnimatedScale(
                              scale: selected ? 1.08 : 1.0,
                              duration: navDuration,
                              curve: SportBuddyMotion.spring,
                              child: Icon(
                                selected ? tab.activeIcon : tab.icon,
                                size: 22,
                                color: fg,
                              ),
                            ),
                          ),
                          const SizedBox(height: 3),
                          AnimatedDefaultTextStyle(
                            duration: navDuration,
                            curve: SportBuddyMotion.spring,
                            style: ((selected
                                        ? Theme.of(context).textTheme.labelSmall
                                        : Theme.of(context)
                                              .textTheme
                                              .labelMedium) ??
                                    const TextStyle())
                                .copyWith(
                                  fontSize: 11,
                                  height: 1.0,
                                  color: selected
                                      ? SportBuddyColors.inkOf(context)
                                      : SportBuddyColors.mutedOf(context),
                                ),
                            child: Text(
                              tab.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _AnimatedTabStack extends StatefulWidget {
  const _AnimatedTabStack({
    required this.index,
    required this.children,
  });

  final int index;
  final List<Widget> children;

  @override
  State<_AnimatedTabStack> createState() => _AnimatedTabStackState();
}

class _AnimatedTabStackState extends State<_AnimatedTabStack> {
  double _opacity = 1.0;
  double _offsetY = 0.0;

  @override
  void didUpdateWidget(covariant _AnimatedTabStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index &&
        !MediaQuery.of(context).disableAnimations) {
      setState(() {
        _opacity = 0.0;
        _offsetY = 0.018;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {
          _opacity = 1.0;
          _offsetY = 0.0;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final duration = SportBuddyMotion.resolve(
      context,
      SportBuddyMotion.snappy,
    );
    return AnimatedOpacity(
      opacity: _opacity,
      duration: duration,
      curve: SportBuddyMotion.spring,
      child: AnimatedSlide(
        offset: Offset(0, _offsetY),
        duration: duration,
        curve: SportBuddyMotion.spring,
        child: IndexedStack(
          index: widget.index,
          children: widget.children,
        ),
      ),
    );
  }
}
