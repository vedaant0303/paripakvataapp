import 'package:flutter/material.dart';

/// App-wide color palette based on sophisticated color scheme
/// Teal, Sage, Beige, Coral, and muted tones
class AppColors {
  AppColors._(); // Private constructor to prevent instantiation

  // Primary Colors (from the palette image)
  static const Color deepTeal = Color(0xFF006978);
  static const Color softTeal = Color(0xFF40A4C4);
  static const Color sage = Color(0xFFEAEFED);
  static const Color lightBeige = Color(0xFFFEFCFB);
  static const Color coral = Color(0xFFFF6F61);
  static const Color softPink = Color(0xFFE37C72);

  // Neutral Colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color offWhite = Color(0xFFFAF8F6);
  static const Color lightGray = Color(0xFFF5F5F5);
  static const Color mediumGray = Color(0xFFBDBDBD);
  static const Color darkGray = Color(0xFF757575);
  static const Color charcoal = Color(0xFF333333);

  // Accent Colors
  static const Color mint = Color(0xFF98D8C8);
  static const Color lavender = Color(0xFFB8A4C9);
  static const Color peach = Color(0xFFFFB6A3);
  static const Color softYellow = Color(0xFFF7E7B4);
  static const Color skyBlue = Color(0xFF87CEEB);

  // Status Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFB74D);
  static const Color error = Color(0xFFEF5350);
  static const Color info = Color(0xFF42A5F5);

  // Gradient Collections
  static const LinearGradient tealGradient = LinearGradient(
    colors: [deepTeal, softTeal],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient sageGradient = LinearGradient(
    colors: [sage, Color(0xFFD4E3DC)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient coralGradient = LinearGradient(
    colors: [coral, softPink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient beigeGradient = LinearGradient(
    colors: [lightBeige, Color(0xFFF5EDE4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient mintGradient = LinearGradient(
    colors: [mint, Color(0xFF7CC5B5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient lavenderGradient = LinearGradient(
    colors: [lavender, Color(0xFFA58BB8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient peachGradient = LinearGradient(
    colors: [peach, Color(0xFFFF9F89)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient skyGradient = LinearGradient(
    colors: [skyBlue, Color(0xFF6CB4E4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Section-specific color schemes
  static const List<Color> scannerColors = [softTeal, Color(0xFF5BB9D1)];
  static const List<Color> aiColors = [lavender, Color(0xFF9B86B5)];
  static const List<Color> dietColors = [mint, Color(0xFF7CC5B5)];
  static const List<Color> exerciseColors = [skyBlue, Color(0xFF6CB4E4)];
  static const List<Color> appointmentColors = [peach, Color(0xFFFF9F89)];
  static const List<Color> doctorColors = [softTeal, Color(0xFF4FABC4)];
  static const List<Color> mentalHealthColors = [lavender, Color(0xFFA58BB8)];
  static const List<Color> musicColors = [mint, Color(0xFF82D0C0)];
  static const List<Color> booksColors = [sage, Color(0xFFD4E3DC)];

  // Background colors
  static const Color scaffoldBackground = Color(0xFFFAF8F6);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color surfaceColor = Color(0xFFF5F5F5);
}
