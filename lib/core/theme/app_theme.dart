import 'package:flutter/material.dart';

class AppTheme {
  static const Color bgDark = Color(0xFF101413);
  static const Color cardDark = Color(0xFF171C1B);
  static const Color inputFill = Color(0xFF232928);
  static const Color yellowAccent = Color(0xFFF4D03F);
  static const Color emeraldAccent = Color(0xFF2ECC71);

  static ThemeData get darkElevationTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgDark,
      colorScheme: const ColorScheme.dark(
        primary: yellowAccent,
        onPrimary: Colors.black,
        secondary: emeraldAccent,
        onSecondary: Colors.black,
        surface: cardDark,
        onSurface: Colors.white,
        error: Colors.redAccent,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: bgDark,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: yellowAccent.withOpacity(0.22), width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        labelStyle: const TextStyle(color: Colors.white70, fontSize: 14),
        hintStyle: const TextStyle(color: Colors.white38, fontSize: 14),
        prefixIconColor: yellowAccent,
        suffixIconColor: Colors.white60,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.white12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.white12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: yellowAccent, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: yellowAccent,
          foregroundColor: Colors.black,
          disabledBackgroundColor: inputFill,
          disabledForegroundColor: Colors.white38,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: yellowAccent,
          foregroundColor: Colors.black,
          disabledBackgroundColor: inputFill,
          disabledForegroundColor: Colors.white38,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: yellowAccent),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: inputFill,
        selectedColor: yellowAccent.withOpacity(0.22),
        checkmarkColor: yellowAccent,
        labelStyle: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600),
        secondaryLabelStyle: const TextStyle(color: yellowAccent, fontSize: 12, fontWeight: FontWeight.bold),
        side: const BorderSide(color: Colors.white12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: yellowAccent,
        inactiveTrackColor: inputFill,
        thumbColor: yellowAccent,
        overlayColor: yellowAccent.withOpacity(0.15),
        valueIndicatorColor: yellowAccent,
        valueIndicatorTextStyle: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? Colors.black : Colors.white60,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? yellowAccent : inputFill,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardDark,
        indicatorColor: yellowAccent.withOpacity(0.2),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: yellowAccent);
          }
          return const IconThemeData(color: Colors.white60);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(color: yellowAccent, fontWeight: FontWeight.bold, fontSize: 12);
          }
          return const TextStyle(color: Colors.white60, fontSize: 12);
        }),
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: yellowAccent,
        unselectedLabelColor: Colors.white60,
        indicatorColor: yellowAccent,
      ),
    );
  }
}