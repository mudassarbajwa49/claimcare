// lib/core/constants/app_colors.dart
import 'package:flutter/material.dart';

class AppColors {
  // Primary - Burgundy/Maroon
  static const Color primary = Color(0xFF800020);
  static const Color primaryDark = Color(0xFF5C0016);
  static const Color primaryLight = Color(0xFFAD1457);
  static const Color primarySurface = Color(0xFFFCE4EC);

  // Secondary - White
  static const Color secondary = Color(0xFFFFFFFF);

  // Background
  static const Color background = Color(0xFFF8F8FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF5F5F5);

  // Accent
  static const Color accent = Color(0xFFE8D0D8);
  static const Color accentLight = Color(0xFFF9EEF2);

  // Status Colors
  static const Color success = Color(0xFF2E7D32);
  static const Color successLight = Color(0xFFE8F5E9);
  static const Color warning = Color(0xFFE65100);
  static const Color warningLight = Color(0xFFFFF3E0);
  static const Color error = Color(0xFFC62828);
  static const Color errorLight = Color(0xFFFFEBEE);
  static const Color info = Color(0xFF0277BD);
  static const Color infoLight = Color(0xFFE3F2FD);
  static const Color purple = Color(0xFF6A1B9A);
  static const Color purpleLight = Color(0xFFF3E5F5);

  // Text
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF5A5A7A);
  static const Color textHint = Color(0xFF9E9E9E);
  static const Color textLight = Color(0xFFFFFFFF);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Borders
  static const Color border = Color(0xFFE0E0E0);
  static const Color borderLight = Color(0xFFF0F0F0);
  static const Color divider = Color(0xFFEEEEEE);

  // Shadows
  static const Color shadow = Color(0x1A000000);
  static const Color shadowMedium = Color(0x26000000);

  // Claim Status Colors
  static const Color statusDraft = Color(0xFF757575);
  static const Color statusSubmitted = Color(0xFF0277BD);
  static const Color statusPendingHospital = Color(0xFFE65100);
  static const Color statusHospitalVerified = Color(0xFF2E7D32);
  static const Color statusHospitalRejected = Color(0xFFC62828);
  static const Color statusPendingInsurance = Color(0xFFE65100);
  static const Color statusAdditionalDocs = Color(0xFF6A1B9A);
  static const Color statusApproved = Color(0xFF2E7D32);
  static const Color statusRejected = Color(0xFFC62828);
  static const Color statusPaymentProcessing = Color(0xFF0277BD);
  static const Color statusPaid = Color(0xFF1B5E20);
  static const Color statusCompleted = Color(0xFF1B5E20);

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF800020), Color(0xFFAD1457)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF800020), Color(0xFF5C0016)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
