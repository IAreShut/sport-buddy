import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/app_state.dart';
import '../../theme/sport_buddy_theme.dart';
import '../../widgets/neo_button.dart';
import '../../widgets/sport_buddy_logo.dart';
import '../../widgets/sport_chip.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _locationCtrl = TextEditingController(text: 'Shah Alam, Selangor');

  String _skillLevel = 'Beginner';
  final Set<int> _selectedSportIds = {};
  bool _obscurePassword = true;

  static const _skills = ['Beginner', 'Intermediate', 'Advanced'];
  static const _cityPresets = [
    'Shah Alam, Selangor',
    'Subang Jaya, Selangor',
    'Bangi, Selangor',
    'Melaka',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final state = context.read<AppState>();
    final ok = await state.register(
      fullName: _nameCtrl.text,
      email: _emailCtrl.text,
      password: _passwordCtrl.text,
      location: _locationCtrl.text,
      skillLevel: _skillLevel,
      favouriteSportIds: _selectedSportIds.toList(),
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else if (state.noticeMessage != null) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: SportBuddyColors.bgOf(context),
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: Border(
          bottom: BorderSide(
            color: SportBuddyColors.lineOf(context),
            width: 2,
          ),
        ),
        title: const SportBuddyLogo(size: 24),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Semantics(
              button: true,
              excludeSemantics: true,
              label: state.isDarkMode
                  ? 'Switch to light mode'
                  : 'Switch to dark mode',
              child: InkWell(
                onTap: state.toggleThemeMode,
                borderRadius: SportBuddyRadii.pill,
                child: Container(
                  constraints: const BoxConstraints(
                    minHeight: 48,
                    minWidth: 48,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: SportBuddyColors.cardOf(context),
                    borderRadius: SportBuddyRadii.pill,
                    border: Border.all(
                      color: SportBuddyColors.controlLineOf(context),
                      width: 2,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        state.isDarkMode
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded,
                        size: 16,
                        color: SportBuddyColors.inkOf(context),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        state.isDarkMode ? 'Light' : 'Dark',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Join your team.',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  'Create your player profile to join local games across Malaysia.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: SportBuddyColors.cardOf(context),
                    borderRadius: SportBuddyRadii.card,
                    border: Border.all(
                      color: SportBuddyColors.inkOf(context),
                      width: 2.5,
                    ),
                    boxShadow: SportBuddyShadows.featuredCard(context),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (state.errorMessage != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.errorContainer,
                            borderRadius: SportBuddyRadii.row,
                            border: Border.all(
                              color: SportBuddyColors.errorLineOf(context),
                              width: 1.5,
                            ),
                          ),
                          child: Text(
                            state.errorMessage!,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.error,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      _label(context, 'Full Name'),
                      Semantics(
                        label: 'Full Name',
                        child: TextFormField(
                          controller: _nameCtrl,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            hintText: 'Your full name',
                            prefixIcon: Icon(Icons.person_outline_rounded),
                          ),
                          validator: (v) => (v?.trim().isEmpty ?? true)
                              ? 'Enter your full name.'
                              : null,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _label(context, 'Email'),
                      Semantics(
                        label: 'Email',
                        child: TextFormField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            hintText: 'you@example.com',
                            prefixIcon: Icon(Icons.mail_outline_rounded),
                          ),
                          validator: (v) {
                            final value = v?.trim() ?? '';
                            if (value.isEmpty || !value.contains('@')) {
                              return 'Enter a valid email address.';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      _label(context, 'Password'),
                      Semantics(
                        label: 'Password',
                        child: TextFormField(
                          controller: _passwordCtrl,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            hintText: 'At least 6 characters',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              constraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 48,
                              ),
                              tooltip: _obscurePassword
                                  ? 'Show password'
                                  : 'Hide password',
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                              ),
                            ),
                          ),
                          validator: (v) => (v ?? '').length < 6
                              ? 'Password must be at least 6 characters.'
                              : null,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _label(context, 'City / Area'),
                      Semantics(
                        label: 'City or area',
                        child: TextFormField(
                          controller: _locationCtrl,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            hintText: 'e.g., Shah Alam, Selangor',
                            prefixIcon: Icon(Icons.location_on_outlined),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: _cityPresets
                            .map(
                              (city) => SportChip(
                                label: city.split(',').first,
                                selected: _locationCtrl.text == city,
                                onTap: () =>
                                    setState(() => _locationCtrl.text = city),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 14),
                      _label(context, 'Skill Level'),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: _skills
                            .map(
                              (skill) => SportChip(
                                label: skill,
                                selected: _skillLevel == skill,
                                onTap: () =>
                                    setState(() => _skillLevel = skill),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 14),
                      _label(
                        context,
                        'Favourite Sports (pick any)',
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: state.sports
                            .map(
                              (sport) => SportChip(
                                sportSlug: sport.slug,
                                label: sport.name,
                                selected: _selectedSportIds.contains(sport.id),
                                onTap: () {
                                  setState(() {
                                    if (_selectedSportIds.contains(sport.id)) {
                                      _selectedSportIds.remove(sport.id);
                                    } else {
                                      _selectedSportIds.add(sport.id);
                                    }
                                  });
                                },
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 20),
                      NeoButton(
                        label: 'Create Account',
                        icon: Icons.check_circle_outline_rounded,
                        loading: state.busy,
                        fullWidth: true,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Center(
                  child: TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      foregroundColor: SportBuddyColors.pinkTextOf(context),
                    ),
                    onPressed: () {
                      state.clearError();
                      Navigator.of(context).pop();
                    },
                    child: const Text('Already have an account? Sign In'),
                  ),
                ),
              ],
            ),
          ),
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
