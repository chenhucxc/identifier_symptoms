import 'package:flutter/material.dart';

class PlaceholderWidget {
  /// 行间距
  static getLineSpace({double gapWidth = 0.0, double gapHeight = 0.0}) {
    return SizedBox(width: gapWidth, height: gapHeight);
  }

  /// 小圆点
  static getCircleDot({
    double radius = 5,
    Color dotColor = const Color(0xFF27BA87),
    margin = const EdgeInsets.only(top: 0),
  }) {
    return Container(
      margin: margin,
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        color: dotColor,
        borderRadius: BorderRadius.all(Radius.circular(radius)),
      ),
    );
  }

  /// 横向的直线
  static getHorizontalDivider({double lineSize = 1, color = Colors.grey}) {
    return Divider(height: lineSize, color: color);
  }

  /// 横向的渐变色直线
  static getHorizontalGradientDivider({
    double lineSize = 0.5,
    List<Color> gradientColors = const [Color(0xFF2B2B35), Color(0xFF444453)],
  }) {
    return Container(
      width: double.infinity,
      height: lineSize,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
        ),
      ),
    );
  }

  /// 竖向的直线
  static getVerticalDivider({
    double lineSize = 1,
    color = Colors.white54,
    double marginTop = 1,
    double marginBottom = 1,
  }) {
    return VerticalDivider(
      width: lineSize,
      thickness: lineSize,
      indent: marginTop,
      endIndent: marginBottom,
      color: color,
    );
  }
}
