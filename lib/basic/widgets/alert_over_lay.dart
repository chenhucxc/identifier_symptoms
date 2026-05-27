import 'package:flutter/material.dart';

import '../tools/color_util.dart';

typedef AlertDisappearHandler = void Function();

class AlertOverLay {
  static OverlayEntry? _overlayEntry;
  static AlertDisappearHandler? _disappearHandler;

  // container: 支持传入widget，不传则为空的container
  // isClickBlankDisappear: 是否设置点击空白处隐藏分享弹窗，默认为点击空白处隐藏
  static void show(
    BuildContext context, {
    Size? childLocation,
    Size? childViewSize,
    bool isClickBlankDisappear = true,
    AlertDisappearHandler? disappearHandler,
    Color backgroundColor = Colors.transparent,
    double radius = 8.0,
    Gradient backgroundGradient = ColorUtil.kLinerGradientDark,
    Widget? customChild,
  }) {
    Size size = MediaQuery.sizeOf(context);
    _disappearHandler = disappearHandler;
    var viewWidth = childViewSize?.width ?? 200;
    var viewHeight = childViewSize?.height ?? 200;
    _overlayEntry = OverlayEntry(
      builder: (BuildContext context) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            if (isClickBlankDisappear) AlertOverLay.removeOverlay();
          },
          child: Container(
            color: backgroundColor,
            constraints: const BoxConstraints.expand(),
            child: Stack(
              children: [
                Positioned(
                  left:
                      childLocation?.width ?? (size.width / 2 - viewWidth / 2),
                  top:
                      childLocation?.height ??
                      (size.height / 2 - viewHeight / 2),
                  child: Container(
                    width: viewWidth,
                    height: viewHeight,
                    decoration: BoxDecoration(
                      shape: BoxShape.rectangle,
                      borderRadius: BorderRadius.circular(radius),
                      gradient: backgroundGradient,
                    ),
                    child: customChild ?? Container(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    Overlay.of(context).insert(_overlayEntry!);
  }

  static void removeOverlay() {
    if (_disappearHandler != null) {
      _disappearHandler?.call();
    }
    _overlayEntry?.remove();
    _overlayEntry = null;
  }
}
