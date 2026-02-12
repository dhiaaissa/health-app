import 'package:flutter/material.dart';

// ══════════════════════════════════════════════════════════════
// ENHANCED THEME - Unified Design System for SurgeryPrepa
// ══════════════════════════════════════════════════════════════

class AppColors {
  // Primary Blues
  static const Color primaryDeep = Color(0xFF0D47A1);
  static const Color primary = Color(0xFF1565C0);
  static const Color primaryMedium = Color(0xFF1E88E5);
  static const Color primaryLight = Color(0xFF42A5F5);
  static const Color primaryLighter = Color(0xFF64B5F6);
  static const Color primarySurface = Color(0xFFE3F2FD);
  static const Color primaryBg = Color(0xFFF0F4FF);

  // Accent
  static const Color accent = Color(0xFF7C4DFF);
  static const Color accentLight = Color(0xFFB388FF);
  static const Color teal = Color(0xFF00897B);
  static const Color tealLight = Color(0xFF4DB6AC);
  static const Color orange = Color(0xFFE65100);
  static const Color orangeLight = Color(0xFFFF8A65);
  static const Color amber = Color(0xFFFFA726);
  static const Color green = Color(0xFF43A047);
  static const Color greenLight = Color(0xFF66BB6A);
  static const Color red = Color(0xFFE53935);
  static const Color redLight = Color(0xFFEF5350);

  // Neutrals
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF4A4A6A);
  static const Color textTertiary = Color(0xFF8E8EA0);
  static const Color textHint = Color(0xFFABABBD);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF5F7FF);
  static const Color background = Color(0xFFF0F4FF);
  static const Color border = Color(0xFFE8EAF6);
  static const Color borderLight = Color(0xFFF0F0F8);
  static const Color divider = Color(0xFFEEEEF2);
  static const Color cardShadow = Color(0x0F1565C0);
}

class AppGradients {
  static const LinearGradient primaryHeader = LinearGradient(
    colors: [Color(0xFF0D47A1), Color(0xFF1565C0), Color(0xFF42A5F5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient primaryButton = LinearGradient(
    colors: [Color(0xFF1565C0), Color(0xFF1E88E5), Color(0xFF42A5F5)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient disabledButton = LinearGradient(
    colors: [Color(0xFFBDBDBD), Color(0xFFCFCFCF)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF00897B), Color(0xFF26A69A)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient cardBorder = LinearGradient(
    colors: [Color(0xFFE8EAF6), Color(0xFFD1D5F0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient accentSurface(Color color) => LinearGradient(
        colors: [color.withOpacity(0.15), color.withOpacity(0.05)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
}

class AppShadows {
  static const List<BoxShadow> header = [
    BoxShadow(
      color: Color(0x401565C0),
      blurRadius: 20,
      offset: Offset(0, 8),
    ),
  ];

  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x0A000000),
      blurRadius: 10,
      offset: Offset(0, 2),
    ),
    BoxShadow(
      color: Color(0x0F1565C0),
      blurRadius: 20,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> cardHover = [
    BoxShadow(
      color: Color(0x141565C0),
      blurRadius: 24,
      offset: Offset(0, 6),
    ),
  ];

  static const List<BoxShadow> button = [
    BoxShadow(
      color: Color(0x401565C0),
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ];

  static List<BoxShadow> soft(Color color) => [
        BoxShadow(
          color: color.withOpacity(0.08),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ];
}

class AppRadius {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 28;
  static const double header = 32;
}

class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
}

class AppTextStyles {
  static const TextStyle screenTitle = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    height: 1.3,
    letterSpacing: -0.3,
  );

  static const TextStyle screenSubtitle = TextStyle(
    fontSize: 14,
    color: AppColors.textTertiary,
    height: 1.6,
    letterSpacing: 0.1,
  );

  static const TextStyle headerTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: Colors.white,
    letterSpacing: 0.3,
  );

  static const TextStyle cardTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: 0.1,
  );

  static const TextStyle cardSubtitle = TextStyle(
    fontSize: 13,
    color: AppColors.textTertiary,
    height: 1.4,
    letterSpacing: 0.1,
  );

  static const TextStyle buttonText = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: Colors.white,
    letterSpacing: 0.5,
  );

  static const TextStyle labelSmall = TextStyle(
    fontSize: 12,
    color: AppColors.textTertiary,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
  );

  static const TextStyle sectionHeader = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: 0.1,
  );

  static const TextStyle body = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    height: 1.5,
    letterSpacing: 0.15,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 13,
    color: AppColors.textTertiary,
    height: 1.4,
    letterSpacing: 0.1,
  );
}
