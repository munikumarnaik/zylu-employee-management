import 'package:material_ui/material_ui.dart';

/// The interface is neutral on purpose: green is the only strong colour, so it
/// always means "active for more than five years".
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.canvas,
    required this.surface,
    required this.subtle,
    required this.line,
    required this.ink,
    required this.muted,
    required this.greenSurface,
    required this.greenLine,
    required this.green,
    required this.onGreen,
  });

  final Color canvas;
  final Color surface;
  final Color subtle;
  final Color line;
  final Color ink;
  final Color muted;
  final Color greenSurface;
  final Color greenLine;
  final Color green;
  final Color onGreen;

  static const light = AppColors(
    canvas: Color(0xFFF4F5F6),
    surface: Color(0xFFFFFFFF),
    subtle: Color(0xFFECEEF0),
    line: Color(0xFFDFE2E6),
    ink: Color(0xFF15191E),
    muted: Color(0xFF5C6570),
    greenSurface: Color(0xFFDFF5E6),
    greenLine: Color(0xFF56B87C),
    green: Color(0xFF12693A),
    onGreen: Color(0xFFFFFFFF),
  );

  static const dark = AppColors(
    canvas: Color(0xFF0E1114),
    surface: Color(0xFF171B20),
    subtle: Color(0xFF232930),
    line: Color(0xFF2B323A),
    ink: Color(0xFFF1F3F5),
    muted: Color(0xFFA0A9B4),
    greenSurface: Color(0xFF11301E),
    greenLine: Color(0xFF2E8653),
    green: Color(0xFF6FDC9A),
    onGreen: Color(0xFF07210F),
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      canvas: mix(canvas, other.canvas),
      surface: mix(surface, other.surface),
      subtle: mix(subtle, other.subtle),
      line: mix(line, other.line),
      ink: mix(ink, other.ink),
      muted: mix(muted, other.muted),
      greenSurface: mix(greenSurface, other.greenSurface),
      greenLine: mix(greenLine, other.greenLine),
      green: mix(green, other.green),
      onGreen: mix(onGreen, other.onGreen),
    );
  }
}

extension ThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  TextTheme get text => Theme.of(this).textTheme;
}

ThemeData buildTheme(Brightness brightness) {
  final c = brightness == Brightness.light ? AppColors.light : AppColors.dark;
  final error = brightness == Brightness.light
      ? const Color(0xFFB3261E)
      : const Color(0xFFFF9D94);

  final scheme =
      ColorScheme.fromSeed(
        seedColor: c.ink,
        brightness: brightness,
        dynamicSchemeVariant: DynamicSchemeVariant.monochrome,
      ).copyWith(
        primary: c.ink,
        onPrimary: c.surface,
        surface: c.surface,
        surfaceContainerLow: c.surface,
        surfaceContainer: c.surface,
        surfaceContainerHigh: c.surface,
        surfaceContainerHighest: c.subtle,
        onSurface: c.ink,
        onSurfaceVariant: c.muted,
        outline: c.line,
        outlineVariant: c.line,
        error: error,
        surfaceTint: Colors.transparent,
      );

  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );

  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
  );
  const buttonSize = Size(48, 48);
  const buttonText = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );

  TextStyle style(
    double size,
    FontWeight weight, {
    Color? color,
    double? spacing,
  }) => TextStyle(
    fontSize: size,
    fontWeight: weight,
    color: color ?? c.ink,
    letterSpacing: spacing ?? 0,
    height: 1.35,
  );

  return ThemeData(
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.canvas,
    fontFamily: 'Plus Jakarta Sans',
    extensions: [c],
    textTheme: TextTheme(
      headlineMedium: style(30, FontWeight.w700, spacing: -0.8),
      headlineSmall: style(26, FontWeight.w700, spacing: -0.6),
      titleLarge: style(20, FontWeight.w700, spacing: -0.3),
      titleMedium: style(16, FontWeight.w600, spacing: -0.1),
      bodyLarge: style(15, FontWeight.w500),
      bodyMedium: style(14, FontWeight.w500),
      bodySmall: style(13, FontWeight.w500, color: c.muted),
      labelLarge: style(14, FontWeight.w600),
      labelMedium: style(12, FontWeight.w600),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      hintStyle: TextStyle(color: c.muted),
      labelStyle: TextStyle(color: c.muted),
      errorMaxLines: 2,
      enabledBorder: border(c.line),
      focusedBorder: border(c.ink, 1.5),
      errorBorder: border(error),
      focusedErrorBorder: border(error, 1.5),
      border: border(c.line),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: buttonSize,
        shape: buttonShape,
        textStyle: buttonText,
        padding: const EdgeInsets.symmetric(horizontal: 20),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: buttonSize,
        shape: buttonShape,
        textStyle: buttonText,
        side: BorderSide(color: c.line),
        padding: const EdgeInsets.symmetric(horizontal: 20),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(textStyle: buttonText, shape: buttonShape),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: c.surface,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: c.line),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      width: 380,
      backgroundColor: c.ink,
      contentTextStyle: buttonText.copyWith(color: c.surface),
      shape: buttonShape,
    ),
  );
}
