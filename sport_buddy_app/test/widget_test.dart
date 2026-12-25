import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sport_buddy_app/main.dart';
import 'package:sport_buddy_app/providers/app_state.dart';
import 'package:sport_buddy_app/services/demo_repository.dart';

void main() {
  testWidgets('Shows login screen in demo mode when signed out', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState(DemoRepository());
    await state.initialize();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const SportBuddyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Find your team.'), findsOneWidget);
    expect(find.text('Find your court.'), findsOneWidget);
    expect(find.text('Try Demo User'), findsOneWidget);
  });
}
