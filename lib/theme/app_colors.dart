import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color navy    = Color(0xFF0D1B4B);
  static const Color navy2   = Color(0xFF1A3A8F);
  static const Color accent  = Color(0xFF2563EB);
  static const Color light   = Color(0xFFDBEAFE);
  static const Color gold    = Color(0xFFF59E0B);
  static const Color success = Color(0xFF10B981);
  static const Color danger  = Color(0xFFEF4444);
  static const Color appBg   = Color(0xFFF8FAFC);
  static const Color ink     = Color(0xFF0F172A);
  static const Color muted   = Color(0xFF64748B);
  static const Color border  = Color(0xFFE2E8F0);
  static const Color white   = Color(0xFFFFFFFF);

  static const LinearGradient navyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [navy, navy2],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [gold, Color(0xFFFBBF24)],
  );

  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0D1B4B), Color(0xFF1A3A8F), Color(0xFF0D1B4B)],
  );
}