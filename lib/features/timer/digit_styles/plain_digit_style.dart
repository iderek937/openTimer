import 'package:material_ui/material_ui.dart';

import 'digit_style.dart';

class PlainDigitStyle extends DigitStyle {
  const PlainDigitStyle();

  @override
  Widget build(
    BuildContext context, {
    required String text,
    required double fontSize,
  }) {
    return Text(
      text,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onSurface,
        height: 1,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
