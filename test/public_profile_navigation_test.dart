import 'package:MCCompanion/l10n/app_localizations.dart';
import 'package:MCCompanion/mobile/navigation/bottom_nav_bar.dart';
import 'package:MCCompanion/screens/public_profile_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'tapping Connector on PublicProfileScreen pops back to root and invokes callback once',
    (tester) async {
      final navKey = GlobalKey<NavigatorState>();
      var connectorCalls = 0;

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navKey,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: Center(child: Text('root-shell'))),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('root-shell'), findsOneWidget);

      navKey.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => PublicProfileScreen(
            username: 'steve',
            onGoToConnector: () => connectorCalls++,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(PublicProfileScreen), findsOneWidget);
      expect(find.byType(BottomGlassSimpleNavBar), findsOneWidget);

      final connectorButton = find.descendant(
        of: find.byType(BottomGlassSimpleNavBar),
        matching: find.byType(GestureDetector),
      );
      expect(connectorButton, findsOneWidget);

      await tester.tap(connectorButton);
      await tester.pumpAndSettle();

      expect(find.byType(PublicProfileScreen), findsNothing);
      expect(find.text('root-shell'), findsOneWidget);
      expect(navKey.currentState!.canPop(), isFalse);
      expect(connectorCalls, 1);
    },
  );

  testWidgets(
    'tapping Connector after stacked PublicProfileScreen pushes returns cleanly to root',
    (tester) async {
      final navKey = GlobalKey<NavigatorState>();
      var connectorCalls = 0;

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navKey,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: Center(child: Text('root-shell'))),
        ),
      );
      await tester.pumpAndSettle();

      for (final username in ['steve', 'alex']) {
        navKey.currentState!.push(
          MaterialPageRoute<void>(
            builder: (_) => PublicProfileScreen(
              username: username,
              onGoToConnector: () => connectorCalls++,
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      final connectorButton = find.descendant(
        of: find.byType(BottomGlassSimpleNavBar),
        matching: find.byType(GestureDetector),
      );
      expect(connectorButton, findsOneWidget);

      await tester.tap(connectorButton);
      await tester.pumpAndSettle();

      expect(find.byType(PublicProfileScreen), findsNothing);
      expect(find.text('root-shell'), findsOneWidget);
      expect(navKey.currentState!.canPop(), isFalse);
      expect(connectorCalls, 1);
    },
  );
}
