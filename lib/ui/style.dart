import 'package:flutter/painting.dart';

abstract final class Palette {
  static const ink = Color(0xFF1C1719);
  static const green = Color(0xFF61BD38);
  static const greenText = Color(0xFF2B7312);
  static const offWhite = Color(0xFFF5EDEA);
  static const white = Color(0xFFFFFFFF);
}

abstract final class Fonts {
  static const heading = 'MochiyPopOne';
  static const body = 'ZenMaruGothic';
}

TextStyle headingStyle(double size, {Color color = Palette.ink}) => TextStyle(
  fontFamily: Fonts.heading,
  fontSize: size,
  height: 1.25,
  color: color,
);

TextStyle bodyStyle(double size, {Color color = Palette.ink}) => TextStyle(
  fontFamily: Fonts.body,
  fontWeight: FontWeight.w700,
  fontSize: size,
  height: 1.65,
  color: color,
);
