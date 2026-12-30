import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/main.dart';
import 'package:portfolio_website/models/project_model.dart';
import 'package:portfolio_website/pages/my_apps_page.dart';

void main() {
  testWidgets('Portfolio app renders hero and AI Money Manager on desktop',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MyApp());
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('Abdur Rahman'), findsWidgets);
    expect(find.text('AI Money Manager'), findsOneWidget);
    expect(find.text('Get APK'), findsWidgets);
    expect(
      projects.any(
        (p) => p.title == 'AI Money Manager' && p.hasApk,
      ),
      isTrue,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('Portfolio app renders cleanly on mobile width',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MyApp());
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('AI Money Manager'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('MyAppsPage lists AI Money Manager and filters by search',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaterialApp(home: MyAppsPage()));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('AI Money Manager'), findsWidgets);

    await tester.enterText(find.byType(TextField), 'Money');
    await tester.pump();

    expect(find.text('AI Money Manager'), findsWidgets);
    expect(find.text('FitTrack'), findsNothing);
  });
}
