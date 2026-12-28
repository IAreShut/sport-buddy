import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/demo_seed.dart';
import '../../providers/app_state.dart';
import '../../theme/sport_buddy_theme.dart';
import '../../widgets/neo_button.dart';
import '../../widgets/sport_chip.dart';

class HostActivitySheet extends StatefulWidget {
  const HostActivitySheet({super.key});

  @override
  State<HostActivitySheet> createState() => _HostActivitySheetState();
}

class _HostActivitySheetState extends State<HostActivitySheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _locationCtrl = TextEditingController(
    text: DemoSeed.venues.first.name,
  );
  final _descCtrl = TextEditingController();

  int? _sportId;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 20, minute: 0);
  int _maxPlayers = 8;
  bool _submitting = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final sports = context.read<AppState>().sports;
    _sportId ??= sports.isNotEmpty ? sports.first.id : null;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _locationCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = _selectedDate.isBefore(today) ? today : _selectedDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: today.add(const Duration(days: 180)),
    );
    if (!mounted || picked == null) return;
    setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (!mounted || picked == null) return;
    setState(() => _selectedTime = picked);
  }

  Future<void> _publish() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    if (_sportId == null) {
      setState(
        () => _error = 'Sport categories are unavailable right now. Please try again.',
      );
      return;
    }
    final startsAt = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );
    if (!startsAt.isAfter(DateTime.now())) {
      setState(() => _error = 'Please choose a future date and time.');
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    final preset = DemoSeed.matchVenue(_locationCtrl.text);
    final state = context.read<AppState>();
    final ok = await state.createActivity(
      title: _titleCtrl.text,
      sportId: _sportId!,
      location: _locationCtrl.text,
      startsAt: startsAt,
      maxPlayers: _maxPlayers,
      description: _descCtrl.text,
      latitude: preset?.latitude,
      longitude: preset?.longitude,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (ok) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Activity submitted! Waiting for Admin approval.'),
        ),
      );
    } else {
      setState(
        () => _error =
            state.errorMessage ?? 'Could not publish activity. Please try again.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final maxHeight = MediaQuery.of(context).size.height * 0.9;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: BoxDecoration(
        color: SportBuddyColors.cardOf(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        border: Border(
          top: BorderSide(color: SportBuddyColors.lineOf(context), width: 2),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: SportBuddyColors.lineOf(context),
                borderRadius: SportBuddyRadii.pill,
              ),
            ),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    12,
                    20,
                    24 + MediaQuery.of(context).viewInsets.bottom,
                  ),
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Host New Activity',
                                style: Theme.of(context).textTheme.headlineSmall,
                              ),
                              Text(
                                'Share a game with players near you',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Close',
                          onPressed: () => Navigator.of(context).pop(),
                          style: IconButton.styleFrom(
                            backgroundColor: SportBuddyColors.softOf(context),
                            side: BorderSide(
                              color: SportBuddyColors.lineOf(context),
                              width: 2,
                            ),
                          ),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _label(context, 'Activity Title'),
                    TextFormField(
                      controller: _titleCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Friday Night Badminton Doubles',
                      ),
                      validator: (v) => (v?.trim().length ?? 0) < 3
                          ? 'Enter an activity title.'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    _label(context, 'Sport Category'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: state.sports
                          .map(
                            (s) => SportChip(
                              sportSlug: s.slug,
                              label: s.name,
                              selected: _sportId == s.id,
                              onTap: () => setState(() => _sportId = s.id),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _label(context, 'Date'),
                              OutlinedButton.icon(
                                onPressed: _pickDate,
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(double.infinity, 48),
                                  foregroundColor: SportBuddyColors.inkOf(context),
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: SportBuddyRadii.row,
                                  ),
                                  side: BorderSide(
                                    color: SportBuddyColors.controlLineOf(context),
                                    width: 2,
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.calendar_today_rounded,
                                  size: 16,
                                ),
                                label: Text(
                                  DateFormat('d MMM y').format(_selectedDate),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _label(context, 'Time'),
                              OutlinedButton.icon(
                                onPressed: _pickTime,
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(double.infinity, 48),
                                  foregroundColor: SportBuddyColors.inkOf(context),
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: SportBuddyRadii.row,
                                  ),
                                  side: BorderSide(
                                    color: SportBuddyColors.controlLineOf(context),
                                    width: 2,
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.schedule_rounded,
                                  size: 16,
                                ),
                                label: Text(_selectedTime.format(context)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _label(context, 'Venue Preset'),
                    Semantics(
                      label: 'Venue Preset',
                      child: DropdownButtonFormField<String>(
                        initialValue: DemoSeed.venues
                                .any((v) => v.name == _locationCtrl.text)
                            ? _locationCtrl.text
                            : null,
                        isExpanded: true,
                        dropdownColor: SportBuddyColors.cardOf(context),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: SportBuddyColors.inkOf(context),
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Choose a venue preset',
                        ),
                        items: DemoSeed.venues
                            .map(
                              (v) => DropdownMenuItem(
                                value: v.name,
                                child: Text(
                                  '${v.name} (${v.city})',
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: SportBuddyColors.inkOf(context),
                                      ),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _locationCtrl.text = value);
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    Semantics(
                      label: 'Custom venue address',
                      child: TextFormField(
                        controller: _locationCtrl,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          hintText: 'Or type a custom court address',
                          prefixIcon: Icon(Icons.location_on_outlined),
                        ),
                        validator: (v) => (v?.trim().isEmpty ?? true)
                            ? 'Enter a venue location.'
                            : null,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: SportBuddyColors.blueOf(context),
                        borderRadius: SportBuddyRadii.row,
                        border: Border.all(
                          color: SportBuddyColors.lineOf(context),
                          width: 2,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Max Players',
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Row(
                            children: [
                              IconButton(
                                tooltip: 'Decrease players',
                                onPressed: _maxPlayers > 2
                                    ? () => setState(() => _maxPlayers -= 1)
                                    : null,
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                              Text(
                                '$_maxPlayers',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              IconButton(
                                tooltip: 'Increase players',
                                onPressed: _maxPlayers < 40
                                    ? () => setState(() => _maxPlayers += 1)
                                    : null,
                                icon: const Icon(Icons.add_circle_outline),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _label(context, 'Notes (optional)'),
                    TextFormField(
                      controller: _descCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Skill notes, court number, equipment...',
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    NeoButton(
                      label: 'Submit for Approval',
                      icon: Icons.rocket_launch_rounded,
                      fullWidth: true,
                      loading: _submitting,
                      onPressed: _publish,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
