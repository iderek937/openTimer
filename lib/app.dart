import 'package:material_ui/material_ui.dart';

import 'package:opentimer/core/theme/app_theme.dart';
import 'package:opentimer/features/timer/presentation/screens/minute_picker_screen.dart';

class OpenTimerApp extends StatelessWidget {
  const OpenTimerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OpenTimer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.plain,
      home: const MinutePickerScreen(),
    );
  }
}
