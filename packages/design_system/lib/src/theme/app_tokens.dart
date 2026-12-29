import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  static const background = Color(0xFF0E0B0C);
  static const surface = Color(0xFF191416);
  static const surfaceLight = Color(0xFF251E21);
  static const accent = Color(0xFFFF5722);
  static const glowOrange = Color(0xFFFF6E40);
  static const ink = Color(0xFFF7F4F2);
  static const muted = Color(0xFF9E9496);
}

class AppGradients {
  const AppGradients._();

  static const orange = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF7043), Color(0xFFFF5722)],
  );

  static const purple = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
  );

  static const teal = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF14B8A6), Color(0xFF0F766E)],
  );

  static const pink = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEC4899), Color(0xFFBE185D)],
  );
}

class AppRadius {
  const AppRadius._();

  static const md = 16.0;
  static const lg = 24.0;
  static const pill = 999.0;

  static final mdBorder = BorderRadius.circular(md);
  static final lgBorder = BorderRadius.circular(lg);
  static final pillBorder = BorderRadius.circular(pill);
}
