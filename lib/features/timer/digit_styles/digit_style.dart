import 'package:material_ui/material_ui.dart';

abstract class DigitStyle {
  const DigitStyle();

  Widget build(
    BuildContext context, {
    required String text,
    required double fontSize,
  });
}
