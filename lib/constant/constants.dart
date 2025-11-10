import 'package:flutter/material.dart';

class AppColors {
  static const background = Color(0xFF0A0A0A);
  static const primary = Color(0xFF6366F1);
  static const textWhite = Color(0xFFFFFFFF);
  static const placeholderGray = Color(0xFF9CA3AF);
  static const borderGray = Color(0xFF4B5563);
  static const cardFill = Color(0xFF1F2937);
}

class AppTextStyles {
  static const headingBold = TextStyle(
    fontFamily: 'SpaceGrotesk',
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.textWhite,
  );

  static const captionRegular = TextStyle(
    fontFamily: 'SpaceGrotesk',
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: AppColors.placeholderGray,
  );

  static const bodyRegular = TextStyle(
    fontFamily: 'SpaceGrotesk',
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: AppColors.textWhite,
  );

  static const buttonMedium = TextStyle(
    fontFamily: 'SpaceGrotesk',
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.textWhite,
  );
}