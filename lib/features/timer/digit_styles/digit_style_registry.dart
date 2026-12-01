import 'digit_style.dart';
import 'plain_digit_style.dart';

// This enum is a fixed list of choices. These are our styles.
enum DigitStyleType { plain }

class DigitStyleRegistry {
  DigitStyleRegistry._();

  // Give it a type, get back the matching style.
  // When we add a new style, we only add one line to this switch.
  static DigitStyle byType(DigitStyleType type) {
    switch (type) {
      case DigitStyleType.plain:
        return const PlainDigitStyle();
    }
  }
}
