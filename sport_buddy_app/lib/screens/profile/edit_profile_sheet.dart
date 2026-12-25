import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/app_state.dart';
import '../../theme/sport_buddy_theme.dart';
import '../../widgets/neo_button.dart';
import '../../widgets/sport_chip.dart';

class EditProfileSheet extends StatefulWidget {
  const EditProfileSheet({super.key});

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _availabilityCtrl;
  late final TextEditingController _bioCtrl;
  late String _skillLevel;
  late bool _discoverable;
  bool _saving = false;
  String? _error;

  static const _skills = ['Beginner', 'Intermediate', 'Advanced'];

  @override
  void initState() {
    super.initState();
    final user = context.read<AppState>().currentUser;
    _nameCtrl = TextEditingController(text: user?.fullName ?? '');
    _locationCtrl = TextEditingController(text: user?.location ?? '');
    _availabilityCtrl = TextEditingController(
      text: user?.availability ?? 'Weeknights & Weekends',
    );
    _bioCtrl = TextEditingController(text: user?.bio ?? '');
    _skillLevel = user?.skillLevel ?? 'Beginner';
    _discoverable = user?.isDiscoverable ?? true;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _locationCtrl.dispose();
    _availabilityCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final state = context.read<AppState>();
    final current = state.currentUser;
    if (current == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final ok = await state.updateProfile(
      current.copyWith(
        fullName: _nameCtrl.text.trim(),
        location: _locationCtrl.text.trim(),
        availability: _availabilityCtrl.text.trim(),
        bio: _bioCtrl.text.trim(),
        skillLevel: _skillLevel,
        isDiscoverable: _discoverable,
      ),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated.')),
      );
    } else {
      setState(
        () => _error =
            state.errorMessage ?? 'Could not update profile. Please try again.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
                        Text(
                          'Edit Profile',
                          style: Theme.of(context).textTheme.headlineSmall,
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
                    const SizedBox(height: 12),
                    _label(context, 'Full Name'),
                    Semantics(
                      label: 'Full Name',
                      child: TextFormField(
                        controller: _nameCtrl,
                        validator: (v) => (v?.trim().isEmpty ?? true)
                            ? 'Enter your name.'
                            : null,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _label(context, 'Location'),
                    Semantics(
                      label: 'Location',
                      child: TextFormField(
                        controller: _locationCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Shah Alam, Selangor',
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _label(context, 'Availability'),
                    Semantics(
                      label: 'Availability',
                      child: TextFormField(
                        controller: _availabilityCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Weeknights & Weekends',
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _label(context, 'Skill Level'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: _skills
                          .map(
                            (skill) => SportChip(
                              label: skill,
                              selected: _skillLevel == skill,
                              onTap: () => setState(() => _skillLevel = skill),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 12),
                    _label(context, 'Short Bio'),
                    Semantics(
                      label: 'Short Bio',
                      child: TextFormField(
                        controller: _bioCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText: 'Tell teammates what games you enjoy...',
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Show me in Find Teammates'),
                      value: _discoverable,
                      onChanged: (v) => setState(() => _discoverable = v),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        _error!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    NeoButton(
                      label: 'Save Changes',
                      fullWidth: true,
                      loading: _saving,
                      onPressed: _save,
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
