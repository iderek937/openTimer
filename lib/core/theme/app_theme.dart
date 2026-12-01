import 'package:material_ui/material_ui.dart';

class AppTheme {
  AppTheme._();

  static final ThemeData plain = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: Colors.white,
    colorScheme: const ColorScheme.light(
      surface: Colors.white,
      onSurface: Colors.black,
    ),
  );
}
