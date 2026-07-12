import 'package:flutter/material.dart';

/// HelpDesk Lite design tokens — an "ops console" direction: a dark
/// sidebar/ink surface paired with a bright signal-blue accent, flat
/// bordered cards instead of heavy shadows, and a single semantic color
/// system shared by ticket status and priority across the whole app.
class AppTheme {
  AppTheme._();

  // Brand tokens
  static const Color ink = Color(0xFF0B1220);
  static const Color inkSurface = Color(0xFF141B2E);
  static const Color inkBorder = Color(0xFF232B40);
  static const Color cloud = Color(0xFFF6F7FB);
  static const Color paper = Color(0xFFFFFFFF);
  static const Color signalBlue = Color(0xFF2F6FED);
  static const Color border = Color(0xFFE3E6EE);
  static const Color textInk = Color(0xFF101828);
  static const Color textSlate = Color(0xFF5B6472);

  // Semantic ticket colors — shared by status and priority badges so the
  // whole app reads from one palette instead of duplicated hex values.
  static const Color statusOpen = signalBlue;
  static const Color statusInProgress = Color(0xFFD97706);
  static const Color statusResolved = Color(0xFF16A34A);
  static const Color statusDelayed = Color(0xFFDC2626);

  static const Color priorityLow = Color(0xFF64748B);
  static const Color priorityMedium = Color(0xFFD97706);
  static const Color priorityHigh = Color(0xFFDC2626);

  static const String monospaceFontFamily = 'monospace';

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: signalBlue,
      brightness: Brightness.light,
    ).copyWith(
      primary: signalBlue,
      surface: paper,
      onSurface: textInk,
      onSurfaceVariant: textSlate,
      outlineVariant: border,
      error: statusDelayed,
    );

    final baseTextTheme = ThemeData(brightness: Brightness.light).textTheme;
    final textTheme = baseTextTheme.copyWith(
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        color: textInk,
      ),
      headlineSmall: baseTextTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: textInk,
      ),
      titleLarge: baseTextTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: textInk,
      ),
      titleMedium: baseTextTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: textInk,
      ),
      bodyLarge: baseTextTheme.bodyLarge?.copyWith(color: textInk),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(color: textInk),
      labelLarge: baseTextTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        color: textInk,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: cloud,
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: paper,
        foregroundColor: textInk,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: border),
        ),
        color: paper,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cloud,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: signalBlue, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: statusDelayed),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: signalBlue,
          foregroundColor: Colors.white,
          minimumSize: const Size(120, 46),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, letterSpacing: 0.1),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textInk,
          minimumSize: const Size(120, 46),
          side: const BorderSide(color: border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: signalBlue,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: ink,
        selectedIconTheme: const IconThemeData(color: Colors.white),
        unselectedIconTheme: IconThemeData(color: Colors.white.withValues(alpha: 0.55)),
        selectedLabelTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        unselectedLabelTextStyle: TextStyle(color: Colors.white.withValues(alpha: 0.55)),
        indicatorColor: signalBlue,
        useIndicator: true,
      ),
      drawerTheme: const DrawerThemeData(backgroundColor: ink),
      dividerTheme: const DividerThemeData(color: border, thickness: 1),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ink,
        contentTextStyle: const TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  /// Semantic color for a ticket status value (matches [statusOpen]/etc).
  static Color colorForStatusValue(String value) {
    switch (value) {
      case 'open':
        return statusOpen;
      case 'in_progress':
        return statusInProgress;
      case 'resolved':
        return statusResolved;
      case 'delayed':
        return statusDelayed;
      default:
        return textSlate;
    }
  }

  /// Semantic color for a ticket priority value (matches [priorityLow]/etc).
  static Color colorForPriorityValue(String value) {
    switch (value) {
      case 'low':
        return priorityLow;
      case 'medium':
        return priorityMedium;
      case 'high':
        return priorityHigh;
      default:
        return textSlate;
    }
  }
}
