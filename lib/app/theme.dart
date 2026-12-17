import 'package:flutter/material.dart';

const navy = Color(0xff102a43),
    blue = Color(0xff2057d4),
    green = Color(0xff116743),
    amber = Color(0xff925000),
    line = Color(0xffdce4ef);
final fieldTheme = ThemeData(
  scaffoldBackgroundColor: const Color(0xfff5f7fa),
  colorScheme: ColorScheme.fromSeed(seedColor: blue)
      .copyWith(primary: blue, onSurface: navy, surface: Colors.white),
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.white,
    foregroundColor: navy,
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: blue,
    foregroundColor: Colors.white,
    elevation: 3,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: line),
    ),
  ),
  cardTheme: CardThemeData(
    color: Colors.white,
    elevation: 0,
    margin: EdgeInsets.zero,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: line),
    ),
  ),
);
