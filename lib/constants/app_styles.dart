import 'package:flutter/material.dart';

class AppStyles {

  // ========== Text Styles ==========
  static const TextStyle heading = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: Colors.white,
    letterSpacing: -0.5,
  );

  static const TextStyle title = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );

  static const TextStyle subtitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  static const TextStyle body = TextStyle(
    fontSize: 14,
    color: Colors.white,
  );

  static const TextStyle bodySecondary = TextStyle(
    fontSize: 14,
    color: Color(0xFFB3B3B3),
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    color: Color(0xFFB3B3B3),
  );

  // ========== Input Decoration ==========
  static InputDecoration inputDecoration(String label, {IconData? icon}) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Color(0xFFB3B3B3)),
      prefixIcon: icon != null
          ? Icon(icon, color: const Color(0xFFB3B3B3))
          : null,
      filled: true,
      fillColor: const Color(0xFF282828),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF1DB954), width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }

  // ========== Button Styles ==========
  static ButtonStyle primaryButton = ElevatedButton.styleFrom(
    backgroundColor: const Color(0xFF1DB954),
    foregroundColor: Colors.white,
    minimumSize: const Size(double.infinity, 50),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(25),
    ),
    textStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.bold,
      letterSpacing: 1,
    ),
  );

  static ButtonStyle secondaryButton = OutlinedButton.styleFrom(
    foregroundColor: Colors.white,
    minimumSize: const Size(double.infinity, 50),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(25),
    ),
    side: const BorderSide(color: Color(0xFFB3B3B3)),
    textStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.bold,
    ),
  );

  // ========== Card Decoration ==========
  static BoxDecoration cardDecoration = BoxDecoration(
    color: const Color(0xFF181818),
    borderRadius: BorderRadius.circular(8),
  );

  static BoxDecoration cardDecorationLight = BoxDecoration(
    color: const Color(0xFF282828),
    borderRadius: BorderRadius.circular(8),
  );
}
