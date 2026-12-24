import 'package:flutter/material.dart';

abstract final class AppStyle {
  static const navy = Color(0xFF3C4E69);
  static const blue = Color(0xFF6C83A4);
  static const yellow = Color(0xFFF3B43F);
  static const success = Color(0xFF39745F);
  static const error = Color(0xFF9B4657);
  static const motion = Duration(milliseconds: 220);
  static const cardRadius = 24.0;
  static const buttonRadius = 20.0;
  static ThemeData theme(ThemeData base) => base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: Colors.white,
      displayColor: Colors.white,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: blue,
        foregroundColor: Colors.white,
        disabledBackgroundColor: navy,
        disabledForegroundColor: Colors.white70,
        minimumSize: const Size(64, 64),
        textStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        animationDuration: motion,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(buttonRadius),
        ),
      ),
    ),
  );
}
