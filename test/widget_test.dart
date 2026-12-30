import 'package:currency/app.dart';
import 'package:currency/models/converter_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

Future<void> _pumpApp(WidgetTester tester, {bool isDown = false}) async {
  tester.view
    ..physicalSize = const Size(412, 915)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    CurrencyApp(
      rates: FakeRates(isDown: isDown),
      settings: FakeSettings(
        const ConverterSettings(codes: ['MYR', 'SGD'], typedText: '3'),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('typing in one currency updates the others', (tester) async {
    await _pumpApp(tester);
    expect(find.text('0.94'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), '12.5');
    await tester.pumpAndSettle();
    expect(find.text('40.01'), findsOneWidget);
  });

  testWidgets('adds a currency from the add page', (tester) async {
    await _pumpApp(tester);
    await tester.tap(find.text('Add currency'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'japan');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Japanese yen'));
    await tester.pumpAndSettle();

    expect(find.text('Add currency'), findsOneWidget);
    expect(find.text('Japanese yen'), findsOneWidget);
  });

  testWidgets('a short swipe shows Pin and Delete', (tester) async {
    await _pumpApp(tester);
    await tester.drag(find.text('SGD'), const Offset(-100, 0));
    await tester.pumpAndSettle();
    expect(find.text('Pin'), findsOneWidget);

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('SGD'), findsNothing);
  });

  testWidgets('opens history and closes it', (tester) async {
    await _pumpApp(tester);
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('1 MYR ='), findsOneWidget);
    expect(find.text('Up 25.0% in 5 years'), findsOneWidget);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Add currency'), findsOneWidget);
  });

  testWidgets('asks to connect when there are no rates', (tester) async {
    await _pumpApp(tester, isDown: true);
    expect(find.text('Connect once to get rates'), findsOneWidget);
  });
}
