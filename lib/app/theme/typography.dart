import 'package:material_ui/material_ui.dart';

class BrainTypography {
  BrainTypography._();

  static const String editorialSerif = 'serif';

  static TextStyle brandWordmark(Color ink) => TextStyle(
        fontFamily: editorialSerif,
        fontSize: 30,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        height: 1.15,
        color: ink,
      );

  static TextStyle screenTitle(Color ink) => TextStyle(
        fontFamily: editorialSerif,
        fontSize: 24,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        height: 1.2,
        color: ink,
      );

  static TextStyle questionPrompt(Color ink) => TextStyle(
        fontFamily: editorialSerif,
        fontSize: 22,
        fontWeight: FontWeight.w500,
        height: 1.42,
        letterSpacing: -0.1,
        color: ink,
      );

  static TextStyle sectionEyebrow(Color color) => TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.3,
        height: 1.2,
        color: color,
      );

  static TextStyle metricValue(Color ink) => TextStyle(
        fontFamily: editorialSerif,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.1,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: ink,
      );

  static TextStyle body(Color ink) => TextStyle(
        fontSize: 15.5,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: ink,
      );

  static TextStyle caption(Color color) => TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: color,
      );
}
