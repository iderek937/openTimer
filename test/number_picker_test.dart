import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:opentimer/widgets/number_picker.dart';

void main() {
  Widget buildPicker({
    required ValueChanged<int> onSelected,
    ValueChanged<int>? onChanged,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: NumberPicker(
          min: 1,
          max: 60,
          initial: 5,
          onSelected: onSelected,
          onChanged: onChanged,
        ),
      ),
    );
  }

  testWidgets('shows the initial number', (tester) async {
    await tester.pumpWidget(buildPicker(onSelected: (_) {}));
    expect(find.text('5'), findsOneWidget);
  });

  testWidgets('tapping the centered number calls onSelected', (tester) async {
    int? selected;
    await tester.pumpWidget(buildPicker(onSelected: (v) => selected = v));

    await tester.tap(find.text('5'));
    await tester.pump();

    expect(selected, 5);
  });

  testWidgets('scrolling up moves to the next number without selecting', (
    tester,
  ) async {
    int? selected;
    int? changed;
    await tester.pumpWidget(
      buildPicker(
        onSelected: (v) => selected = v,
        onChanged: (v) => changed = v,
      ),
    );

    // Drag more than half a slot upward so it snaps to the next number.
    await tester.drag(find.byType(PageView), const Offset(0, -300));
    await tester.pumpAndSettle();

    expect(changed, 6);
    expect(selected, isNull);

    await tester.tap(find.text('6'));
    await tester.pump();

    expect(selected, 6);
  });
}
