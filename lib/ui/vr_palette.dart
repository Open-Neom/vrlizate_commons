import 'package:material_ui/material_ui.dart';

/// Unified optical color palette for VRlizate SDK HUDs, controls, and dialogs.
///
/// Consolidates the recurring optical cyan/emerald/slate tokens previously
/// duplicated across `vrlizate_joystick`, `vrlizate_scene`, `vrlizate_home`,
/// `vrlizate_tracking`, `vrlizate_cinema`, and `vrlizate_retro`.
abstract final class VrPalette {
  /// Primary optical cyan accent (`0xFF00E5FF`).
  static const Color cyanAccent = Color(0xFF00E5FF);

  /// Soft sky highlight (`0xFF38BDF8`).
  static const Color skyAccent = Color(0xFF38BDF8);

  /// Light ice highlight (`0xFF7DD3FC`).
  static const Color iceAccent = Color(0xFF7DD3FC);

  /// Emerald active/connected state (`0xFF10B981`).
  static const Color emerald = Color(0xFF10B981);

  /// Mint positive indicator (`0xFF34D399`).
  static const Color mint = Color(0xFF34D399);

  /// Neon green tracking/signal locked (`0xFF69F0AE`).
  static const Color signalGreen = Color(0xFF69F0AE);

  /// Warm amber warning (`0xFFF59E0B`).
  static const Color amber = Color(0xFFF59E0B);

  /// Orange alert highlight (`0xFFFF9100`).
  static const Color orange = Color(0xFFFF9100);

  /// Coral/red error state (`0xFFEF4444`).
  static const Color danger = Color(0xFFEF4444);

  /// Deep obsidian background tuned for low glare inside VR visors.
  static const Color obsidian = Color(0xFF070B14);

  /// Elevated translucent card surface.
  static const Color surface = Color(0xFF0F172A);

  /// Secondary panel surface.
  static const Color surfaceElevated = Color(0xFF1E293B);

  /// Crisp light primary foreground.
  static const Color textPrimary = Color(0xFFF8FAFC);

  /// Muted secondary HUD text.
  static const Color textSecondary = Color(0xFF94A3B8);

  /// Subtle translucent cyan glass border.
  static const Color glassBorder = Color(0x4038BDF8);
}

/// Shared Flutter [ThemeData] factories optimized for smartphone VR visors
/// and second-phone remote joysticks.
abstract final class VrTheme {
  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: VrPalette.cyanAccent,
      secondary: VrPalette.emerald,
      tertiary: VrPalette.skyAccent,
      surface: VrPalette.surface,
      error: VrPalette.danger,
      onPrimary: VrPalette.obsidian,
      onSecondary: VrPalette.obsidian,
      onSurface: VrPalette.textPrimary,
      onError: Colors.white,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: VrPalette.obsidian,
      cardColor: VrPalette.surface,
      dividerColor: VrPalette.glassBorder,
    );
  }
}
