import 'package:flutter/painting.dart';

abstract final class Palette {
  static const ink = Color(0xFF1C1719);

  /// Text on buttons that are not active yet. 4.6:1 on white.
  static const mutedInk = Color(0xFF757072);
  static const green = Color(0xFF61BD38);
  static const greenText = Color(0xFF2B7312);
  static const paleGreen = Color(0xFFDDF1D3);

  /// Card behind the golden pig, so its black T-shirt stands out.
  static const paleGold = Color(0xFFFFF3C4);

  /// Sky of each stage, from stage 1 to 4.
  static const stageSkies = [
    Color(0xFFA9E0EC),
    Color(0xFFFFB59A),
    Color(0xFF39447F),
    Color(0xFF1B1B33),
  ];

  /// Cut guide background.
  static const guideGreen = Color(0xFF1F3B2C);
  static const offWhite = Color(0xFFF5EDEA);
  static const yellow = Color(0xFFFFCB3D);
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
