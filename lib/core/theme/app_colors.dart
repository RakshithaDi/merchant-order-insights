import 'package:flutter/material.dart';

/// Brand colors taken from the assignment Figma file.
class AppColors {
  static const Color navy = Color(0xFF033D8C);
  static const Color cyan = Color(0xFF0598D1);
  static const Color accent = Color(0xFF1E73BE);
  static const Color background = Color(0xFFF9FCFE);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color text = Color(0xFF1C2834);
  static const Color muted = Color(0xFF8A94A0);
  static const Color line = Color(0xFFE4EAF0);
  static const Color danger = Color(0xFFE15B64);
  static const Color success = Color(0xFF3CB371);
  static const Color warning = Color(0xFFF0A202);

  static const LinearGradient brandGradient = LinearGradient(
    colors: [navy, cyan],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}
