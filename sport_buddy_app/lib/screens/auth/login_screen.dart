import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/demo_seed.dart';
import '../../providers/app_state.dart';
import '../../services/demo_repository.dart';
import '../../theme/sport_buddy_theme.dart';
import '../../widgets/motion_entrance.dart';
import '../../widgets/neo_button.dart';
import '../../widgets/sport_buddy_logo.dart';
import '../../widgets/status_badge.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final state = context.read<AppState>();
    await state.signIn(
      email: _emailCtrl.text,
      password: _passwordCtrl.text,
    );
  }

  Future<void> _demoLogin() async {
    final state = context.read<AppState>();
    await state.signIn(
      email: DemoSeed.users().first.email,
      password: DemoRepository.defaultDemoPassword,
    );
  }

  Future<void> _resetDemo() async {
    final state = context.read<AppState>();
    await state.resetDemoData();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Demo data has been reset.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final disableMotion = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - 40).clamp(0.0, double.infinity),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Flexible(
                        child: SportBuddyLogo.full(height: 62),
                      ),
                      const SizedBox(width: 8),
                      Semantics(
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
                            padding: const EdgeInsets.symmetric(horizontal: 14),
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
                    ],
                  ),
                  MotionEntrance(
                    index: 0,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!state.isLive) ...[
                          const StatusBadge(
                            label: 'Demo Mode',
                            tone: BadgeTone.info,
                            icon: Icons.info_outline_rounded,
                          ),
                          const SizedBox(height: 12),
                        ],
                        Text(
                          'Find your team.',
                          style: Theme.of(context).textTheme.displayLarge
                              ?.copyWith(fontSize: 34),
                        ),
                        const SizedBox(height: 6),
                        Transform.rotate(
                          angle: disableMotion ? 0 : -2 * math.pi / 180,
                          alignment: Alignment.centerLeft,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: SportBuddyColors.softOf(context),
                              borderRadius: SportBuddyRadii.highlight,
                              border: Border.all(
                                color: SportBuddyColors.pink,
                                width: 2,
                              ),
                            ),
                            child: Text(
                              'Find your court.',
                              style: Theme.of(context).textTheme.displayLarge
                                  ?.copyWith(
                                    fontSize: 32,
                                    color: SportBuddyColors.pinkTextOf(context),
                                  ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Join pickleball, padel, tennis, badminton, futsal, and running games around Shah Alam, Klang Valley, and Melaka.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 24),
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
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _AuthModeToggle(
                                  isRegister: false,
                                  onSelectRegister: () {
                                    state.clearError();
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => const RegisterScreen(),
                                      ),
                                    );
                                  },
                                  onSelectLogin: () {},
                                ),
                                const SizedBox(height: 16),
                                if (state.noticeMessage != null) ...[
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: SportBuddyColors.infoBgOf(context),
                                      borderRadius: SportBuddyRadii.row,
                                      border: Border.all(
                                        color: SportBuddyColors.infoLineOf(
                                          context,
                                        ),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Text(
                                      state.noticeMessage!,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: SportBuddyColors.infoInkOf(
                                              context,
                                            ),
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                                if (state.errorMessage != null) ...[
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .errorContainer,
                                      borderRadius: SportBuddyRadii.row,
                                      border: Border.all(
                                        color: SportBuddyColors.errorLineOf(
                                          context,
                                        ),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Text(
                                      state.errorMessage!,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .error,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                                Text(
                                  'Email',
                                  style: Theme.of(context).textTheme.labelMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 6),
                                Semantics(
                                  label: 'Email',
                                  child: TextFormField(
                                    controller: _emailCtrl,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    decoration: const InputDecoration(
                                      hintText: 'you@example.com',
                                      prefixIcon:
                                          Icon(Icons.mail_outline_rounded),
                                    ),
                                    validator: (v) {
                                      final value = v?.trim() ?? '';
                                      if (value.isEmpty ||
                                          !value.contains('@')) {
                                        return 'Enter a valid email address.';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  'Password',
                                  style: Theme.of(context).textTheme.labelMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 6),
                                Semantics(
                                  label: 'Password',
                                  child: TextFormField(
                                    controller: _passwordCtrl,
                                    obscureText: _obscurePassword,
                                    textInputAction: TextInputAction.done,
                                    onFieldSubmitted: (_) => _submit(),
                                    decoration: InputDecoration(
                                      hintText: 'Enter your password',
                                      prefixIcon: const Icon(
                                        Icons.lock_outline_rounded,
                                      ),
                                      suffixIcon: IconButton(
                                        constraints: const BoxConstraints(
                                          minWidth: 48,
                                          minHeight: 48,
                                        ),
                                        tooltip: _obscurePassword
                                            ? 'Show password'
                                            : 'Hide password',
                                        onPressed: () => setState(
                                          () => _obscurePassword =
                                              !_obscurePassword,
                                        ),
                                        icon: Icon(
                                          _obscurePassword
                                              ? Icons.visibility_off_outlined
                                              : Icons.visibility_outlined,
                                        ),
                                      ),
                                    ),
                                    validator: (v) {
                                      if ((v ?? '').length < 6) {
                                        return 'Password must be at least 6 characters.';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(height: 18),
                                NeoButton(
                                  label: 'Sign In',
                                  icon: Icons.arrow_forward_rounded,
                                  loading: state.busy,
                                  fullWidth: true,
                                  onPressed: _submit,
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (!state.isLive) ...[
                          const SizedBox(height: 18),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: SportBuddyColors.softOf(context),
                              borderRadius: SportBuddyRadii.card,
                              border: Border.all(
                                color: SportBuddyColors.lineOf(context),
                                width: 2,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Quick Preview',
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color: SportBuddyColors.pinkTextOf(
                                          context,
                                        ),
                                      ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: NeoButton(
                                        label: 'Try Demo User',
                                        variant: NeoButtonVariant.secondary,
                                        compact: true,
                                        loading: state.busy,
                                        onPressed: _demoLogin,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    NeoButton(
                                      label: 'Reset',
                                      variant: NeoButtonVariant.outline,
                                      compact: true,
                                      onPressed:
                                          state.busy ? null : _resetDemo,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  ),
                  Center(
                    child: Text(
                      'Sport Buddy · Malaysian sports community',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthModeToggle extends StatelessWidget {
  const _AuthModeToggle({
    required this.isRegister,
    required this.onSelectLogin,
    required this.onSelectRegister,
  });

  final bool isRegister;
  final VoidCallback onSelectLogin;
  final VoidCallback onSelectRegister;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: SportBuddyColors.softOf(context),
        borderRadius: SportBuddyRadii.pill,
        border: Border.all(color: SportBuddyColors.lineOf(context), width: 2),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentItem(
              label: 'Login',
              active: !isRegister,
              onTap: onSelectLogin,
            ),
          ),
          Expanded(
            child: _SegmentItem(
              label: 'Register',
              active: isRegister,
              onTap: onSelectRegister,
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentItem extends StatelessWidget {
  const _SegmentItem({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: SportBuddyRadii.pill,
        child: AnimatedContainer(
          duration: SportBuddyMotion.resolve(context, SportBuddyMotion.snappy),
          curve: SportBuddyMotion.spring,
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? SportBuddyColors.pink : Colors.transparent,
            borderRadius: SportBuddyRadii.pill,
            border: active
                ? Border.all(color: SportBuddyColors.lightInk, width: 2)
                : null,
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: active
                  ? SportBuddyColors.lightInk
                  : SportBuddyColors.inkOf(context),
            ),
          ),
        ),
      ),
    );
  }
}
