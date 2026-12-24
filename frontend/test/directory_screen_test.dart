import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zylu_employees/main.dart';
import 'package:zylu_employees/theme/app_theme.dart';
import 'package:zylu_employees/widgets/employee_card.dart';

import 'fake_server.dart';

void main() {
  Future<void> open(
    WidgetTester tester,
    FakeServer server, {
    Size size = const Size(1280, 1000),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ZyluApp(api: server.api));
    await tester.pumpAndSettle();
  }

  Finder cardOf(String name) =>
      find.ancestor(of: find.text(name), matching: find.byType(EmployeeCard));

  Color? cardColor(WidgetTester tester, String name) => tester
      .widget<Material>(
        find
            .descendant(of: cardOf(name), matching: find.byType(Material))
            .first,
      )
      .color;

  testWidgets('R2: only the highlighted employee is green', (tester) async {
    await open(tester, FakeServer());

    expect(cardColor(tester, 'Ananya Rao'), AppColors.light.greenSurface);
    expect(cardColor(tester, 'Bharat Das'), AppColors.light.surface);
    expect(cardColor(tester, 'Chitra Sen'), AppColors.light.surface);
    expect(find.text('Over 5 years'), findsOneWidget);
  });

  testWidgets('R5: a summary tile filters the list', (tester) async {
    await open(tester, FakeServer());
    await tester.tap(find.text('Active, over 5 years'));
    await tester.pumpAndSettle();

    expect(find.byType(EmployeeCard), findsOneWidget);
    expect(find.text('Showing 1 of 3'), findsOneWidget);
  });

  testWidgets('R8: a load error can be retried', (tester) async {
    final server = FakeServer()..isDown = true;
    await open(tester, server);
    expect(find.text('Employees could not be loaded'), findsOneWidget);

    server.isDown = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(EmployeeCard), findsNWidgets(3));
  });

  testWidgets('R8: an empty organisation invites adding someone', (
    tester,
  ) async {
    await open(tester, FakeServer([]));
    expect(find.text('No employees yet'), findsOneWidget);
  });

  testWidgets('R7: server field errors appear, then saving works', (
    tester,
  ) async {
    final server = FakeServer()
      ..validationErrors = {
        'email': ['Another employee already uses this email.'],
      };
    await open(tester, server);

    await tester.tap(find.text('Ananya Rao'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(
      find.text('Another employee already uses this email.'),
      findsOneWidget,
    );

    server.validationErrors = null;
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full name'),
      'Ananya R',
    );
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Ananya R updated'), findsOneWidget);
    expect(server.lastBody!['joined_on'], '2017-03-13');
    expect(server.lastBody!['phone'], isNull);
  });

  testWidgets('R4: the add form requires its fields', (tester) async {
    final server = FakeServer();
    await open(tester, server);
    await tester.tap(find.widgetWithText(FilledButton, 'Add employee'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Add employee').last);
    await tester.pumpAndSettle();

    expect(find.text('Enter a name.'), findsOneWidget);
    expect(find.text('Choose a joining date.'), findsOneWidget);
    expect(server.lastBody, isNull);
  });

  testWidgets('R4: deleting asks first', (tester) async {
    final server = FakeServer();
    await open(tester, server);

    Future<void> chooseDelete() async {
      await tester.tap(find.text('Bharat Das'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Delete Bharat Das?'), findsOneWidget);
    }

    await chooseDelete();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(server.people, hasLength(3));

    await chooseDelete();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(server.people, hasLength(2));
    expect(cardOf('Bharat Das'), findsNothing);
  });

  testWidgets('R9: fits a small phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    // Any overflow fails the test.
    await open(tester, FakeServer(), size: const Size(340, 740));
    expect(find.byType(FloatingActionButton), findsOneWidget);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Full name'), findsOneWidget);
  });
}
