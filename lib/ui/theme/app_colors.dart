import 'package:flutter/material.dart';

abstract final class AppColors {
  static const primary = Color(0xFF007D98);
  static const secondary = Color(0xFF50C8E8);
  static const dark = Color(0xFF102C40);
  static const gray = Color(0xFF64748B);
  static const backgroundLight = Color(0xFFF3F6FA);
  static const surfaceLight = Colors.white;
  static const backgroundDark = Color(0xFF0B1722);
  static const surfaceDark = Color(0xFF152636);
  static const success = Color(0xFF126B3D);
  static const error = Color(0xFFBA3442);
  static const warning = Color(0xFF875700);
}

/// Foreground, background and border are derived together for each brightness.
enum StatusTone { success, warning, danger, info, neutral }

extension StatusToneColors on StatusTone {
  Color foreground(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return switch (this) {
      StatusTone.success => dark ? const Color(0xFF7DE2A8) : AppColors.success,
      StatusTone.warning => dark ? const Color(0xFFFFD178) : AppColors.warning,
      StatusTone.danger => dark ? const Color(0xFFFFA7AF) : AppColors.error,
      StatusTone.info => dark ? const Color(0xFF86D8F1) : const Color(0xFF006A80),
      StatusTone.neutral => dark ? const Color(0xFFB8C6D6) : const Color(0xFF526175),
    };
  }

  Color background(BuildContext context) => foreground(context).withValues(alpha: .10);
  Color border(BuildContext context) => foreground(context).withValues(alpha: .28);
}
