import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/app_config.dart';
import 'data/sport_repository.dart';
import 'providers/app_state.dart';
import 'screens/auth/login_screen.dart';
import 'screens/user_shell.dart';
import 'services/demo_repository.dart';
import 'services/supabase_repository.dart';
import 'theme/sport_buddy_theme.dart';
import 'widgets/phone_frame_wrapper.dart';
import 'widgets/sport_buddy_logo.dart';
import 'widgets/ui_states.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final SportRepository repository;
  if (AppConfig.isSupabaseConfigured) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabaseAnonKey,
    );
    repository = SupabaseRepository(Supabase.instance.client);
  } else {
    repository = DemoRepository();
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(repository)..initialize(),
      child: const SportBuddyApp(),
    ),
  );
}

class SportBuddyApp extends StatelessWidget {
  const SportBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return MaterialApp(
      title: 'Sport Buddy',
      debugShowCheckedModeBanner: false,
      theme: SportBuddyTheme.light,
      darkTheme: SportBuddyTheme.dark,
      themeMode: state.themeMode,
      builder: (context, child) {
        return PhoneFrameWrapper(
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: _RootGate(state: state),
    );
  }
}

class _RootGate extends StatelessWidget {
  const _RootGate({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    if (state.initializing) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 28, 18, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(child: SportBuddyLogo.full(height: 92)),
                const SizedBox(height: 28),
                const SkeletonCard(height: 152),
                const SizedBox(height: 14),
                const SkeletonCard(height: 100),
                const SizedBox(height: 14),
                const SkeletonCard(height: 100),
                const Spacer(),
                Center(
                  child: Text(
                    'Loading games near you...',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (state.isSignedIn) {
      return const UserShell();
    }
    return const LoginScreen();
  }
}
