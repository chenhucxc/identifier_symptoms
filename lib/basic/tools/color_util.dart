import 'package:flutter/material.dart';

class ColorUtil {
  static const Color kPrimaryTextColor = Color(0xFF000000);
  static const Color kPrimaryText1Color = Color.fromRGBO(131, 144, 177, 1);
  static const Color kPrimaryText2Color = Color(0xFF34C759);
  static const Color kPrimaryText3Color = Color(0xFF17B74F);
  static const Color kPrimaryText4Color = Color(0xFFD6DFEA);
  static const Color kPrimarySelectColor = Color(0xFF129C6C);
  static const Color kPrimaryBgColor = Color(0xFFFFFFFF);

  static const Color kPrimaryColor = Color(0xFFFE783D);
  static const Color kPrimaryColor1 = Color(0xFFFFB898);
  static const Color kPrimaryColor2 = Color(0xFFFFEAE1);

  static const kLinerGradientDialogDark = LinearGradient(
    colors: [
      Color.from(alpha: 1, red: 0.953, green: 0.953, blue: 0.961), // 深色
      Color.fromARGB(255, 239, 239, 241),
    ],
    begin: Alignment.centerRight,
    end: Alignment.centerLeft,
  );
  static const kLinerGradientDark = LinearGradient(
    colors: [
      Color(0xFFFE783D), // primary
      Color(0xFFFE783D),
    ],
    begin: Alignment.centerRight,
    end: Alignment.centerLeft,
  );
}
