import 'package:flutter/material.dart';

const _brand = Colors.lightBlue;

final lightTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: _brand),
  useMaterial3: true,
  checkboxTheme: const CheckboxThemeData(visualDensity: VisualDensity.compact),
  inputDecorationTheme: const InputDecorationTheme(
    border: OutlineInputBorder(),
  ),
);

final darkTheme = ThemeData.dark(useMaterial3: true).copyWith(
  colorScheme: ColorScheme.fromSeed(seedColor: _brand, brightness: Brightness.dark),
  inputDecorationTheme: const InputDecorationTheme(
    border: OutlineInputBorder(),
  ),
);
