import 'package:flutter/material.dart';

class AppColors {
  static const Color background = Colors.white;
  static const Color surface = Colors.white;
  static const Color primary = Color(0xFFFF5D8F); // Hot Pink as default
  static const Color textPrimary = Color(0xFF1D1B20);
  static const Color textSecondary = Color(0xFF49454F);
  static const Color ringBackground = Color(0xFFE0E0E0);

  // Rainbow Palette (Pastel/Vibrant)
  // Rainbow Palette (Pastel/Vibrant)
  // Specific "Cute/Lighter" Rainbow for Week Row (ROYGBIP)
  static const List<Color> weekRainbow = [
    Color(0xFFFF8FA3), // Red (Pastel/Cute)
    Color(0xFFFFB480), // Orange
    Color(0xFFF8F38D), // Yellow
    Color(0xFFB5EAD7), // Green
    Color(0xFFA2D2FF), // Blue
    Color(0xFFCDB4DB), // Indigo/Violet
    Color(0xFFFFC6FF), // Purple/Pinkish
  ];

  // Curated 30-Color Palette
  static const List<Color> rainbow = [
    // Pinks & Reds (6)
    Color(0xFFFFCCD5), Color(0xFFFF5D8F), Color(0xFFFF87AB), Color(0xFFE08E88), Color(0xFFF25F5C), Color(0xFFD00000),
    
    // Oranges & Yellows (6)
    Color(0xFFFFF3B0), Color(0xFFFFD60A), Color(0xFFF6E75C), Color(0xFFFFC300), Color(0xFFFFA900), Color(0xFFE09F3E),

    // Greens (6)
    Color(0xFFD9ED92), Color(0xFF8AFF80), Color(0xFFB5E48C), Color(0xFFCCFF33), Color(0xFF76C893), Color(0xFF38B000),

    // Blues & Teals (6)
    Color(0xFFADE8F4), Color(0xFF66E0FF), Color(0xFF48BFE3), Color(0xFF64DFDF), Color(0xFF4CC9F0), Color(0xFF4361EE),

    // Purples & Neutrals (6)
    Color(0xFFE0B1CB), Color(0xFF9C88FF), Color(0xFF7209B7), Color(0xFFF72585), Color(0xFF560BAD), Color(0xFF4A4E69),
  ];

  static const List<Color> palette = rainbow; // Use rainbow for habit selection
}
