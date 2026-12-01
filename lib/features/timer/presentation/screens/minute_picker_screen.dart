import 'package:material_ui/material_ui.dart';
import 'package:opentimer/features/timer/digit_styles/digit_style_registry.dart';
import 'package:opentimer/features/timer/presentation/widgets/minute_wheel.dart';

class MinutePickerScreen extends StatelessWidget {
  const MinutePickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final digitStyle = DigitStyleRegistry.byType(DigitStyleType.plain);

    return Scaffold(
      body: SafeArea(
        child: MinuteWheel(
          digitStyle: digitStyle,
          onMinuteChanged: (minute) {
            debugPrint('Selected minute: $minute');
          },
        ),
      ),
    );
  }
}
