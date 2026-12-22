import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentimer/screens/home_screen.dart';

void main() {
  testWidgets('only the large number dismisses a running or finished timer', (
    tester,
  ) async {
    var now = DateTime.utc(2026);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            padding: EdgeInsets.only(top: 44, bottom: 24),
          ),
          child: HomeScreen(now: () => now),
        ),
      ),
    );
    expect(
      tester.getRect(find.byType(PageView)),
      tester.getRect(find.byType(Scaffold)),
    );
    await tester.tap(find.text('10'));
    await tester.pumpAndSettle();
    expect(find.text('10:00'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    now = now.add(const Duration(minutes: 9, seconds: 1));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('59'), findsOneWidget);
    await tester.tapAt(const Offset(15, 15));
    await tester.pumpAndSettle();
    expect(find.text('00:59'), findsOneWidget);
    await tester.tap(find.text('59'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('00:59'), findsNothing);
    for (final text in tester.widgetList<Text>(find.byType(Text))) {
      expect(int.tryParse(text.data!), isNotNull);
    }
    await tester.tap(find.text('10'));
    await tester.pumpAndSettle();
    now = now.add(const Duration(minutes: 10));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('00:00'), findsOneWidget);
    await tester.tap(find.text('0'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('10'), findsOneWidget);
    expect(find.text('00:00'), findsNothing);
  });
}
