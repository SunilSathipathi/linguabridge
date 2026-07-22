import 'package:flutter/material.dart';

const Color kSeedColor = Color(0xFFE86A33);

final ColorScheme lightColorScheme = ColorScheme.fromSeed(
  seedColor: kSeedColor,
  brightness: Brightness.light,
);

final ColorScheme darkColorScheme = ColorScheme.fromSeed(
  seedColor: kSeedColor,
  brightness: Brightness.dark,
);
