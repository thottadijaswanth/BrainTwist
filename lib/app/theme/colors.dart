import 'package:material_ui/material_ui.dart';

class BrainColors {
  BrainColors._();

  // Light palette: Warm editorial puzzle publication
  static const Color lightBackground = Color(0xFFF7F4EE);
  static const Color lightSurface = Color(0xFFEFEBE2);
  static const Color lightSurfaceElevated = Color(0xFFFBF9F5);
  static const Color lightInkPrimary = Color(0xFF1B1C1E);
  static const Color lightInkSecondary = Color(0xFF5C5B57);
  static const Color lightInkMuted = Color(0xFF8A877F);
  static const Color lightDivider = Color(0xFFDFDBD2);
  static const Color lightAccent = Color(0xFFB84A27);
  static const Color lightAccentSoft = Color(0xFFF2E2DC);
  static const Color lightSuccess = Color(0xFF2D6A4F);
  static const Color lightSuccessSoft = Color(0xFFE5EFEA);
  static const Color lightError = Color(0xFFA43820);
  static const Color lightErrorSoft = Color(0xFFF6E6E2);

  // Dark palette: Warm charcoal ink
  static const Color darkBackground = Color(0xFF151618);
  static const Color darkSurface = Color(0xFF1E2023);
  static const Color darkSurfaceElevated = Color(0xFF25282C);
  static const Color darkInkPrimary = Color(0xFFF2EFE9);
  static const Color darkInkSecondary = Color(0xFFA7A49C);
  static const Color darkInkMuted = Color(0xFF76736C);
  static const Color darkDivider = Color(0xFF2E3136);
  static const Color darkAccent = Color(0xFFD96B47);
  static const Color darkAccentSoft = Color(0xFF33211B);
  static const Color darkSuccess = Color(0xFF52A87E);
  static const Color darkSuccessSoft = Color(0xFF1B2E24);
  static const Color darkError = Color(0xFFE06C53);
  static const Color darkErrorSoft = Color(0xFF35201B);
}

class BrainPalette extends ThemeExtension<BrainPalette> {
  const BrainPalette({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.inkPrimary,
    required this.inkSecondary,
    required this.inkMuted,
    required this.divider,
    required this.accent,
    required this.accentSoft,
    required this.success,
    required this.successSoft,
    required this.error,
    required this.errorSoft,
  });

  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color inkPrimary;
  final Color inkSecondary;
  final Color inkMuted;
  final Color divider;
  final Color accent;
  final Color accentSoft;
  final Color success;
  final Color successSoft;
  final Color error;
  final Color errorSoft;

  static const BrainPalette light = BrainPalette(
    background: BrainColors.lightBackground,
    surface: BrainColors.lightSurface,
    surfaceElevated: BrainColors.lightSurfaceElevated,
    inkPrimary: BrainColors.lightInkPrimary,
    inkSecondary: BrainColors.lightInkSecondary,
    inkMuted: BrainColors.lightInkMuted,
    divider: BrainColors.lightDivider,
    accent: BrainColors.lightAccent,
    accentSoft: BrainColors.lightAccentSoft,
    success: BrainColors.lightSuccess,
    successSoft: BrainColors.lightSuccessSoft,
    error: BrainColors.lightError,
    errorSoft: BrainColors.lightErrorSoft,
  );

  static const BrainPalette dark = BrainPalette(
    background: BrainColors.darkBackground,
    surface: BrainColors.darkSurface,
    surfaceElevated: BrainColors.darkSurfaceElevated,
    inkPrimary: BrainColors.darkInkPrimary,
    inkSecondary: BrainColors.darkInkSecondary,
    inkMuted: BrainColors.darkInkMuted,
    divider: BrainColors.darkDivider,
    accent: BrainColors.darkAccent,
    accentSoft: BrainColors.darkAccentSoft,
    success: BrainColors.darkSuccess,
    successSoft: BrainColors.darkSuccessSoft,
    error: BrainColors.darkError,
    errorSoft: BrainColors.darkErrorSoft,
  );

  @override
  BrainPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? inkPrimary,
    Color? inkSecondary,
    Color? inkMuted,
    Color? divider,
    Color? accent,
    Color? accentSoft,
    Color? success,
    Color? successSoft,
    Color? error,
    Color? errorSoft,
  }) {
    return BrainPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      inkPrimary: inkPrimary ?? this.inkPrimary,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      inkMuted: inkMuted ?? this.inkMuted,
      divider: divider ?? this.divider,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      error: error ?? this.error,
      errorSoft: errorSoft ?? this.errorSoft,
    );
  }

  @override
  BrainPalette lerp(ThemeExtension<BrainPalette>? other, double t) {
    if (other is! BrainPalette) return this;
    return BrainPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      inkPrimary: Color.lerp(inkPrimary, other.inkPrimary, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      success: Color.lerp(success, other.success, t)!,
      successSoft: Color.lerp(successSoft, other.successSoft, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorSoft: Color.lerp(errorSoft, other.errorSoft, t)!,
    );
  }
}

extension BrainPaletteContext on BuildContext {
  BrainPalette get palette =>
      Theme.of(this).extension<BrainPalette>() ?? BrainPalette.light;
}
