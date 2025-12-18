import 'package:flutter/material.dart';

// light mode
ThemeData lightMode = ThemeData(
  brightness: Brightness.light,
  colorScheme: const ColorScheme.light(
    background: Colors.white,
    primary: Colors.white,
    secondary: Colors.black,
    tertiary:  Colors.yellow,
    surface: Colors.white,

    onPrimary: Colors.black,
    onSecondary: Colors.white,
    onSurface: Colors.black,
  ),
  scaffoldBackgroundColor: Colors.white,

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.black, 
      foregroundColor: Colors.white,
  
    ),
  ),
  appBarTheme: AppBarTheme(
    backgroundColor: Colors.white
  )
);

ThemeData darkMode = ThemeData(
  brightness: Brightness.dark,
  colorScheme: const ColorScheme.dark(
    background: Colors.black,
    primary: Colors.black,
    secondary: Colors.white,
   tertiary:  Colors.yellow,

    onPrimary: Colors.white,
    onSecondary: Colors.black,
    onSurface: Colors.white,
  ),
  scaffoldBackgroundColor: Colors.black,

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.white, // Button background in dark mode
      foregroundColor: Colors.black,
    )),
    appBarTheme: AppBarTheme(
    backgroundColor: Colors.black
  )
);
