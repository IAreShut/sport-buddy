import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/app_state.dart';
import '../../theme/sport_buddy_theme.dart';
import '../../widgets/motion_entrance.dart';
import '../../widgets/sport_icon.dart';
import '../../widgets/ui_states.dart';
import 'chat_room_screen.dart';

class ChatsTab extends StatefulWidget {
  const ChatsTab({super.key});

  @override
  State<ChatsTab> createState() => _ChatsTabState();
}

class _ChatsTabState extends State<ChatsTab> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final threads = state.chatThreads.where((t) {
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      return t.title.toLowerCase().contains(q) ||
          t.subtitle.toLowerCase().contains(q);
    }).toList();

    return RefreshIndicator(
      color: SportBuddyColors.pink,
      onRefresh: state.refreshAll,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
        children: [
        Text('Chats', style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 12),
        TextField(
          controller: _searchCtrl,
          onChanged: (v) => setState(() => _query = v),
          decoration: InputDecoration(
            hintText: 'Search groups or teammates...',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      _searchCtrl.clear();
                      setState(() => _query = '');
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
        ),
        const SizedBox(height: 14),
        if (threads.isEmpty)
          EmptyStateCard(
            icon: Icons.chat_bubble_outline_rounded,
            title: 'No matching chats',
            message: 'Try another name or clear your search.',
            actionLabel: 'Clear Search',
            onAction: () {
              _searchCtrl.clear();
              setState(() => _query = '');
            },
          )
        else
          ...List.generate(threads.length, (i) {
            final t = threads[i];
            final surface = i == 0
                ? SportBuddyColors.softOf(context)
                : i == 1
                    ? SportBuddyColors.blueOf(context)
                    : SportBuddyColors.cardOf(context);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: MotionEntrance(
                index: i,
                child: Container(
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: SportBuddyRadii.card,
                  border: Border.all(
                    color: SportBuddyColors.lineOf(context),
                    width: 2,
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ChatRoomScreen(
                            threadKey: t.threadKey,
                            title: t.title,
                            subtitle: t.subtitle,
                          ),
                        ),
                      );
                    },
                    borderRadius: SportBuddyRadii.card,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: SportBuddyColors.cardOf(context),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: SportBuddyColors.inkOf(context),
                              width: 2,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: t.threadKey == 'community:general'
                              ? Icon(
                                  Icons.forum_outlined,
                                  size: 22,
                                  color: SportBuddyColors.inkOf(context),
                                )
                              : t.threadKey.startsWith('sport:')
                                  ? SportIcon(
                                      slug: t.threadKey.substring(6),
                                      size: 24,
                                      color: SportBuddyColors.inkOf(context),
                                    )
                                  : Text(
                                      t.title.trim().isNotEmpty
                                          ? t.title.trim().characters.first
                                                .toUpperCase()
                                          : 'P',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelLarge
                                          ?.copyWith(
                                            color: SportBuddyColors.inkOf(
                                              context,
                                            ),
                                          ),
                                    ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      t.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge
                                          ?.copyWith(fontSize: 16),
                                    ),
                                  ),
                                  if (t.lastMessageAt != null)
                                    Text(
                                      DateFormat('h:mm a').format(
                                        t.lastMessageAt!,
                                      ),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: i < 2
                                                ? SportBuddyColors
                                                      .mutedOnPastelOf(context)
                                                : SportBuddyColors.mutedOf(
                                                    context,
                                                  ),
                                          ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                t.lastMessage ?? t.subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: i < 2
                                          ? SportBuddyColors.mutedOnPastelOf(
                                              context,
                                            )
                                          : SportBuddyColors.mutedOf(context),
                                    ),
                              ),
                            ],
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
          }),
        ],
      ),
    );
  }
}
