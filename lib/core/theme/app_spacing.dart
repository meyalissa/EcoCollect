import 'package:flutter/material.dart';

class AppSpacing {
  AppSpacing._();

  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
  static const xxxl = 32.0;

  /// Horizontal page gutter used on every screen.
  static const page = 20.0;
  static const pagePadding = EdgeInsets.symmetric(horizontal: page);
}

class AppRadius {
  AppRadius._();

  static const sm = 10.0;
  static const md = 16.0;
  static const lg = 22.0;
  static const xl = 28.0;
  static const pill = 100.0;
}

class AppShadows {
  AppShadows._();

  static const soft = [
    BoxShadow(
      color: Color(0x0F17251B),
      blurRadius: 18,
      offset: Offset(0, 6),
    ),
  ];
}
