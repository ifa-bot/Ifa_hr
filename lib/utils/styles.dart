// lib/utils/styles.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ===============================
// NEW COLOR PALETTE
// ===============================
final Color primaryDark = const Color(0xFF251973); // Deep Blue-Purple
final Color secondaryDark = const Color(0xFF241C59); // Dark Navy Blue
final Color accentGold = const Color(0xFFBFA584); // Warm Gold/Beige
final Color neutralBlack = const Color(0xFF0D0D0D); // Pure Black

// Derived colors
final Color backgroundColor = Colors.white;
final Color surfaceColor = const Color(0xFFF5F4FA);
final Color lightSurface = const Color(0xFFFAF9FF);
final Color borderColor = const Color(0xFFE8E6F0);
final Color textSecondary = const Color(0xFF5D5B7A);

// ===============================
// GRADIENT COMBINATIONS
// ===============================
LinearGradient getPrimaryGradient() {
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      primaryDark.withOpacity(0.95),
      secondaryDark.withOpacity(0.9),
      accentGold.withOpacity(0.85),
    ],
  );
}

LinearGradient getSecondaryGradient() {
  return LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [secondaryDark.withOpacity(0.9), primaryDark.withOpacity(0.8)],
  );
}

LinearGradient getCardGradient() {
  return LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [backgroundColor, lightSurface.withOpacity(0.3)],
  );
}

LinearGradient getButtonGradient() {
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryDark, secondaryDark],
  );
}

// ===============================
// STYLE UTILITIES
// ===============================
BoxDecoration elevatedCardDecoration() {
  return BoxDecoration(
    gradient: getCardGradient(),
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: borderColor.withOpacity(0.5)),
    boxShadow: [
      BoxShadow(
        color: neutralBlack.withOpacity(0.1),
        blurRadius: 25,
        offset: const Offset(0, 8),
      ),
      BoxShadow(
        color: surfaceColor.withOpacity(0.2),
        blurRadius: 15,
        offset: const Offset(0, 4),
      ),
    ],
  );
}

BoxDecoration gradientCardDecoration() {
  return BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [primaryDark.withOpacity(0.1), lightSurface.withOpacity(0.2)],
    ),
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: primaryDark.withOpacity(0.2)),
  );
}

BoxDecoration primaryButtonDecoration() {
  return BoxDecoration(
    gradient: getButtonGradient(),
    borderRadius: BorderRadius.circular(12),
    boxShadow: [
      BoxShadow(
        color: primaryDark.withOpacity(0.4),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ],
  );
}

BoxDecoration outlineButtonDecoration() {
  return BoxDecoration(
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: primaryDark.withOpacity(0.5)),
    color: Colors.transparent,
  );
}

TextStyle headingStyle(BuildContext context, {double size = 24}) {
  return GoogleFonts.poppins(
    color: neutralBlack,
    fontSize: scaleFont(context, size),
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
  );
}

TextStyle subheadingStyle(BuildContext context, {double size = 16}) {
  return GoogleFonts.poppins(
    color: neutralBlack.withOpacity(0.8),
    fontSize: scaleFont(context, size),
    fontWeight: FontWeight.w600,
  );
}

TextStyle bodyStyle(BuildContext context, {double size = 12, Color? color}) {
  return GoogleFonts.inter(
    color: color ?? textSecondary,
    fontSize: scaleFont(context, size),
    fontWeight: FontWeight.w400,
  );
}

TextStyle buttonStyle(BuildContext context, {double size = 11.5}) {
  return GoogleFonts.poppins(
    color: Colors.white,
    fontSize: scaleFont(context, size),
    fontWeight: FontWeight.w600,
  );
}

// ===============================
// UTILITY FUNCTIONS
// ===============================
double scaleFont(BuildContext context, double baseSize) {
  final screenWidth = MediaQuery.of(context).size.width;
  final scale = (screenWidth / 375.0).clamp(0.75, 1.25);
  return (baseSize * scale).clamp(8.0, 28.0);
}

BoxDecoration backgroundDecoration() {
  return BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [backgroundColor, lightSurface.withOpacity(0.1)],
    ),
  );
}

String _fmtDate(DateTime d) =>
    "${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";

String _formatDateWithoutYear(DateTime d) {
  const months = [
    "Jan",
    "Feb",
    "Mar",
    "Apr",
    "May",
    "Jun",
    "Jul",
    "Aug",
    "Sep",
    "Oct",
    "Nov",
    "Dec",
  ];
  return "${d.day.toString().padLeft(2, '0')} ${months[d.month - 1]}";
}

String _weekday(DateTime d) {
  const days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
  return days[d.weekday - 1];
}

String _formatShiftName(String shift) {
  switch (shift.toUpperCase()) {
    case 'FIRST-SHIFT':
      return 'Shift 1';
    case 'SECOND SHIFT':
    case 'SECOND-SHIFT':
      return 'Shift 2';
    case 'THIRD SHIFT':
    case 'THIRD-SHIFT':
      return 'Shift 3';
    default:
      return shift;
  }
}
