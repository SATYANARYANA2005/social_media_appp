import 'package:flutter/material.dart';

class AppConstant {
  // ═══════════════════════════════════════════════════════════
  // 🎨 APP CONFIGURATION
  // ═══════════════════════════════════════════════════════════
  static const String APP_NAME = 'Studify';
  static const Color PRIMARY_COLOR = Color(0xFFE4405F);
  static const Color PRIMARY_COLOR_LIGHT = Color(0xFFFF7B98);
  static const Color PRIMARY_COLOR_DARK = Color(0xFFA82641);
  static const Color SECONDARY_COLOR = Color(0xFF560EAD);
  static const Color ACCENT_COLOR = Color(0xFFFFC107);
  static const Color BACKGROUND_COLOR = Color(0xFFF0F2F5);
  static const Color SURFACE_COLOR = Color(0xFFFFFFFF);
  static const Color ERROR_COLOR = Color(0xFFB00020);
  static const Color TEXT_PRIMARY = Color(0xFF1C1E21);
  static const Color TEXT_SECONDARY = Color(0xFF65676B);

  static const Gradient HERO_GRADIENT = LinearGradient(
    colors: [PRIMARY_COLOR, ACCENT_COLOR],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    transform: GradientRotation(135 * 3.14159 / 180),
  );

  static const Gradient BUTTON_GRADIENT = LinearGradient(
    colors: [PRIMARY_COLOR, PRIMARY_COLOR_DARK],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    transform: GradientRotation(135 * 3.14159 / 180),
  );

  // ═══════════════════════════════════════════════════════════
  // 🎨 UI CONSTANTS
  // ═══════════════════════════════════════════════════════════
  static const double PADDING_SMALL = 8.0;
  static const double PADDING_MEDIUM = 16.0;
  static const double PADDING_LARGE = 24.0;

  static const double BORDER_RADIUS_SMALL = 4.0;
  static const double BORDER_RADIUS = 8.0;
  static const double BORDER_RADIUS_LARGE = 16.0;
  static const double BORDER_RADIUS_XL = 24.0;
  static const double BORDER_RADIUS_FULL = 9999.0;

  static const double ELEVATION = 4.0;

  // Font Sizes
  static const double FONT_CAPTION = 12.0;
  static const double FONT_BODY = 14.0;
  static const double FONT_SUBTITLE = 16.0;
  static const double FONT_TITLE = 20.0;
  static const double FONT_HEADLINE = 24.0;
  static const double FONT_DISPLAY = 32.0;
}