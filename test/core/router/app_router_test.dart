// Tests voor de router (GoRouter): adressen, terugpijl en de naam-regel.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:klankie/core/router/app_router.dart';
import 'package:klankie/features/home/presentation/home_screen.dart';
import 'package:klankie/features/letters/presentation/letter_practice_screen.dart';
import 'package:klankie/features/letters/presentation/letters_screen.dart';
import 'package:klankie/features/progress/presentation/reward_screen.dart';
import 'package:klankie/features/welcome/presentation/welcome_screen.dart';

import '../../helpers/test_app.dart';

void main() {
  late TestDeps deps;

  setUp(() {
    deps = TestDeps();
  });

  GoRouter routerOf(WidgetTester tester) {
    return GoRouter.of(tester.element(find.byType(Navigator).first));
  }

  testWidgets('zonder naam altijd naar het welkomstscherm', (tester) async {
    await tester.pumpWidget(await deps.app(savedValues: {}));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);

    routerOf(tester).go(AppRoutes.stars);
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
  });

  testWidgets('met naam gaat /welcome naar het startscherm', (tester) async {
    await tester.pumpWidget(await deps.app());
    await tester.pumpAndSettle();
    routerOf(tester).go(AppRoutes.welcome);
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('diep adres: terugpijl gaat naar het overzicht', (tester) async {
    await tester.pumpWidget(await deps.app());
    await tester.pumpAndSettle();
    routerOf(tester).go(AppRoutes.letter('b'));
    await tester.pumpAndSettle();
    expect(find.byType(LetterPracticeScreen), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(LettersScreen), findsOneWidget);
  });

  testWidgets('een onbekende letter opent het overzicht', (tester) async {
    await tester.pumpWidget(await deps.app());
    await tester.pumpAndSettle();
    routerOf(tester).go('/letters/xyz');
    await tester.pumpAndSettle();
    expect(find.byType(LetterPracticeScreen), findsNothing);
    expect(find.byType(LettersScreen), findsOneWidget);
  });

  testWidgets('beloning zonder score gaat naar start', (tester) async {
    await tester.pumpWidget(await deps.app());
    await tester.pumpAndSettle();
    routerOf(tester).go(AppRoutes.reward);
    await tester.pumpAndSettle();
    expect(find.byType(RewardScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
