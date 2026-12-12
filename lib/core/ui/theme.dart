import 'package:flutter/material.dart';

const _seed = Color(0xFF6B4E9B);

ThemeData buildTheme(Brightness brightness) {
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: _seed, brightness: brightness),
  );
}
