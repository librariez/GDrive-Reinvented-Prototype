import 'package:material_ui/material_ui.dart';

class AppTheme {
  static const Color success = Color(0xFF1E6B3A);
  static const Color onSuccess = Color(0xFFFFFFFF);
  static const Color successContainer = Color(0xFFD7F0DF);
  static const Color onSuccessContainer = Color(0xFF0A2E17);

  static ThemeData get lightTheme {
    final scheme = ColorScheme.light(
      primary: Color(0xFF435f8f),
      surface: Color(0xFFFFFFFF), // bg
      surfaceContainer: Color(0xFFF8F9FD), // sidebar and border for uploads
      onSurface: Color(0xFF18171C), // text or symbols
      onSurfaceVariant: Color(0xFF44454a), // subtitles
      secondaryContainer: Color(0xFFd3e3fd), // buttons bg
      secondary: Color.fromARGB(255, 33, 81, 225),
      tertiaryContainer: Color(0xFF435f8f),
      error: Color(0xFFb00020), // error
      onError: Color(0xFFffffff), // error text
      errorContainer: Color(0xFFfcd8df), // error background
    );

    return ThemeData(
      useMaterial3: true, // container styling allowed
      fontFamily: 'GoogleSans',
      colorScheme: scheme,
      drawerTheme: DrawerThemeData(
        backgroundColor: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
      ),
      textTheme: TextTheme(
        bodyLarge: TextStyle(
          // header
          color: Color(0xFF18171C),
          fontSize: 20,
          fontFamily: 'GoogleSans',
        ),
        bodyMedium: TextStyle(
          // upload text titles
          color: Color(0xFF18171C),
          fontSize: 16,
          fontFamily: 'GoogleSans',
        ),
        bodySmall: TextStyle(
          // subtitles
          color: Color(0xFF44454a),
          fontSize: 14,
          fontFamily: 'GoogleSans',
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        // buttons
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return Color(0xFF435f8f);
            } else {
              return Color(0xFFd3e3fd);
            }
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return Color(0xFFfefefd);
            } else {
              return Color(0xFF18171C);
            }
          }),
        ),
      ),
    );
  }
}