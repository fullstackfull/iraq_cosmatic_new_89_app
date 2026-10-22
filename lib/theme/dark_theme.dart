import 'package:flutter/material.dart';

import '../core/animations/app_animations.dart';

Color _primaryColor = const Color(0xFFC08A5A);
Color _secondaryColor = const Color(0xFFD7A174);
Color _tertiaryColor = const Color(0xFFE5D5C5);

ThemeData dark({Color? primaryColor, Color? secondaryColor}) => ThemeData(
  fontFamily: 'IBM_Plex_Sans_Arabic',
  primaryColor: primaryColor ?? _primaryColor,
  brightness: Brightness.dark,
  highlightColor: const Color(0xFF252525),
  hintColor: const Color(0xFFc7c7c7),
  cardColor: const Color(0xFF1C1C1E),
  scaffoldBackgroundColor: const Color(0xFF1C1C1E),
  splashColor: Colors.transparent,
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: Color(0xFFE9EEF4)), // Text color primary
    bodyMedium: TextStyle(color: Color(0xFFE9EEF4)), // Text color Secondary
    bodySmall: TextStyle(color: Color(0xFFE9EEF4)), // Text color Light grey
  ),
  colorScheme: ColorScheme.dark(
    primary: primaryColor ?? _primaryColor, // Primary Color
    secondary: secondaryColor ?? _secondaryColor, // Secondary Color
    tertiary: _tertiaryColor, // Warning Color
    tertiaryContainer: const Color(0xFF6C7A8E),
    surface: const Color(0xFF2D2D2D),
    onPrimary: const Color(0xFFB7D7FE),
    onTertiaryContainer: const Color(0xFF04BB7B), // Success Color
    primaryContainer: const Color(0xFF208458),
    onSecondaryContainer: const Color(0x912A2A2A),
    outline: const Color(0xff5C8FFC), // Info Color
    onTertiary: const Color(0xFF545252),
    secondaryContainer: const Color(0xFFE9EEF4),
    surfaceContainer: const Color(0xFFFB6C4C),
    error: const Color(0xFFFF4040), // Danger Color
    shadow: const Color(0xFFF4F7FC),
  ),
  pageTransitionsTheme: const PageTransitionsTheme(builders: {
    TargetPlatform.android: PremiumPageTransitionsBuilder(),
    TargetPlatform.iOS: PremiumPageTransitionsBuilder(),
    TargetPlatform.fuchsia: PremiumPageTransitionsBuilder(),
    TargetPlatform.macOS: PremiumPageTransitionsBuilder(),
    TargetPlatform.windows: PremiumPageTransitionsBuilder(),
    TargetPlatform.linux: PremiumPageTransitionsBuilder(),
  }),
);
