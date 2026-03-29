import 'package:flutter/material.dart';
import 'package:gosewabooking/config/constants/colors.dart';
import 'package:gosewabooking/config/theme/font_theme.dart';

ThemeData lightModeTheme = ThemeData(
  useMaterial3: true,
  fontFamily: 'Satoshi',
  brightness: Brightness.light,
  primaryColor: AppColor.primary,
  scaffoldBackgroundColor: AppColor.backgroundLight,
  textTheme: lightTextTheme,
  inputDecorationTheme: inputFieldDecoration,
  colorScheme: ColorScheme.light(
    primary: AppColor.primary,
    secondary: AppColor.secondary,
    surface: AppColor.backgroundLight,
    error: AppColor.errorColor,
  ),
  appBarTheme: AppBarTheme(
    backgroundColor: AppColor.backgroundLight,
    elevation: 0,
    toolbarHeight: 60,
    iconTheme: IconThemeData(color: AppColor.primary),
    titleTextStyle: TextStyle(
      fontFamily: 'Satoshi',
      fontSize: 18,
      fontWeight: FontWeight.w700,
      color: AppColor.darkColor,
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColor.primary,
      foregroundColor: AppColor.whiteColor,
      minimumSize: const Size(double.infinity, 52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      textStyle: const TextStyle(
        fontFamily: 'Satoshi',
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    ),
  ),
  cardTheme: CardThemeData(
    color: AppColor.whiteColor,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(color: AppColor.borderColor, width: 1),
    ),
  ),
);

InputDecorationTheme inputFieldDecoration = InputDecorationTheme(
  hintStyle: TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColor.lightColor,
  ),
  fillColor: AppColor.whiteColor,
  filled: true,
  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  constraints: const BoxConstraints(minWidth: double.maxFinite, minHeight: 52),
  enabledBorder: OutlineInputBorder(
    borderSide: BorderSide(color: AppColor.borderColor, width: 1.5),
    borderRadius: BorderRadius.circular(10),
  ),
  focusedBorder: OutlineInputBorder(
    borderSide: BorderSide(color: AppColor.primary, width: 2),
    borderRadius: BorderRadius.circular(10),
  ),
  errorBorder: OutlineInputBorder(
    borderSide: BorderSide(color: AppColor.errorColor, width: 1.5),
    borderRadius: BorderRadius.circular(10),
  ),
  focusedErrorBorder: OutlineInputBorder(
    borderSide: BorderSide(color: AppColor.errorColor, width: 2),
    borderRadius: BorderRadius.circular(10),
  ),
  border: OutlineInputBorder(
    borderSide: BorderSide(color: AppColor.borderColor, width: 1.5),
    borderRadius: BorderRadius.circular(10),
  ),
);
