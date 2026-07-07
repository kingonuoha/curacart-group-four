import 'package:flutter/material.dart';

/// Exports every Cura Cart design color from one place so screens never need
/// to define brand colors by hand.
abstract final class AppColors {
  static const surface = Color(0xfff9f9ff);
  static const surfaceDim = Color(0xffcfdaf1);
  static const surfaceBright = Color(0xfff9f9ff);
  static const surfaceContainerLowest = Color(0xffffffff);
  static const surfaceContainerLow = Color(0xfff0f3ff);
  static const surfaceContainer = Color(0xffe7eeff);
  static const surfaceContainerHigh = Color(0xffdee8ff);
  static const surfaceContainerHighest = Color(0xffd8e3fa);
  static const onSurface = Color(0xff111c2c);
  static const onSurfaceVariant = Color(0xff40484d);
  static const inverseSurface = Color(0xff263142);
  static const inverseOnSurface = Color(0xffebf1ff);
  static const outline = Color(0xff70787e);
  static const outlineVariant = Color(0xffbfc8ce);
  static const surfaceTint = Color(0xff106685);
  static const primary = Color(0xff00526d);
  static const onPrimary = Color(0xffffffff);
  static const primaryContainer = Color(0xff1a6b8a);
  static const onPrimaryContainer = Color(0xffbce7ff);
  static const inversePrimary = Color(0xff8bcff2);
  static const secondary = Color(0xff006b54);
  static const onSecondary = Color(0xffffffff);
  static const secondaryContainer = Color(0xff72fad1);
  static const onSecondaryContainer = Color(0xff00725a);
  static const tertiary = Color(0xff444d4e);
  static const onTertiary = Color(0xffffffff);
  static const tertiaryContainer = Color(0xff5c6566);
  static const onTertiaryContainer = Color(0xffd9e2e3);
  static const error = Color(0xffba1a1a);
  static const onError = Color(0xffffffff);
  static const errorContainer = Color(0xffffdad6);
  static const onErrorContainer = Color(0xff93000a);
  static const background = Color(0xfff9f9ff);
  static const onBackground = Color(0xff111c2c);
  static const surfaceVariant = Color(0xffd8e3fa);

  static const shadow = Color(0x0a000000);
}
