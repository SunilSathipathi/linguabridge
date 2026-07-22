import 'package:flutter/material.dart';

/// Material typography tuned to LinguaBridge design tokens.
TextTheme appTextTheme(Brightness brightness) {
  final TextTheme baseTextTheme = brightness == Brightness.dark
      ? Typography.material2021().white
      : Typography.material2021().black;

  return baseTextTheme.copyWith(
    displaySmall: baseTextTheme.displaySmall?.copyWith(
      fontFamily: 'Noto Sans',
      fontSize: 36,
      height: 44 / 36,
      fontWeight: FontWeight.w600,
    ),
    headlineMedium: baseTextTheme.headlineMedium?.copyWith(
      fontFamily: 'Noto Sans',
      fontSize: 28,
      height: 36 / 28,
      fontWeight: FontWeight.w600,
    ),
    titleLarge: baseTextTheme.titleLarge?.copyWith(
      fontFamily: 'Noto Sans',
      fontSize: 22,
      height: 28 / 22,
      fontWeight: FontWeight.w600,
    ),
    bodyLarge: baseTextTheme.bodyLarge?.copyWith(
      fontFamily: 'Noto Sans',
      fontSize: 18,
      height: 26 / 18,
      fontWeight: FontWeight.w400,
    ),
    labelLarge: baseTextTheme.labelLarge?.copyWith(
      fontFamily: 'Noto Sans',
      fontSize: 16,
      height: 20 / 16,
      fontWeight: FontWeight.w600,
    ),
    labelMedium: baseTextTheme.labelMedium?.copyWith(
      fontFamily: 'Noto Sans',
      fontSize: 13,
      height: 16 / 13,
      fontWeight: FontWeight.w500,
    ),
  );
}

/// Returns the preferred Indic font family for a BCP-47 language code.
String indicFontFamily(String bcp47) {
  switch (bcp47) {
    case 'ta':
      return 'Noto Sans Tamil';
    case 'te':
      return 'Noto Sans Telugu';
    case 'hi':
    case 'mr':
      return 'Noto Sans Devanagari';
    case 'bn':
      return 'Noto Sans Bengali';
    case 'gu':
      return 'Noto Sans Gujarati';
    case 'kn':
      return 'Noto Sans Kannada';
    case 'ml':
      return 'Noto Sans Malayalam';
    case 'pa':
      return 'Noto Sans Gurmukhi';
    case 'or':
      return 'Noto Sans Oriya';
    default:
      return 'Noto Sans';
  }
}
