import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Single source of truth for typography (Poppins).
class AppText {
  AppText._();

  static TextStyle _p(double size, FontWeight w, {Color? c, double? h}) =>
      GoogleFonts.poppins(
        fontSize: size,
        fontWeight: w,
        color: c ?? AppColors.forestBlack,
        height: h,
      );

  static TextStyle get display => _p(32, FontWeight.w700, h: 1.15);
  static TextStyle get h1 => _p(26, FontWeight.w700, h: 1.2);
  static TextStyle get h2 => _p(20, FontWeight.w600, h: 1.25);
  static TextStyle get h3 => _p(16, FontWeight.w600, h: 1.3);
  static TextStyle get body => _p(14, FontWeight.w400, h: 1.5);
  static TextStyle get bodyMuted =>
      _p(14, FontWeight.w400, c: AppColors.grey, h: 1.5);
  static TextStyle get label => _p(13, FontWeight.w500);
  static TextStyle get caption =>
      _p(12, FontWeight.w400, c: AppColors.grey, h: 1.4);
  static TextStyle get button => _p(15, FontWeight.w600);
  static TextStyle get number => _p(28, FontWeight.w700, h: 1.1);
}
