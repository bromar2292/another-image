import 'package:flutter/widgets.dart';

abstract final class UiConstants {
  static const imageWidthFactor = 0.8;
  static const maxImageWidth = 400.0;

  static double imageWidth(BuildContext context) {
    final mq = MediaQuery.of(context);
    final size = mq.size;
    final verticalInsets = mq.padding.top + mq.padding.bottom;
    final byWidth = (size.width * imageWidthFactor).clamp(0.0, maxImageWidth);
    final byHeight =
        size.height - verticalInsets - buttonGap - minTapTarget - 16.0;
    return byWidth.clamp(0.0, byHeight.clamp(0.0, double.infinity));
  }

  static const borderRadius = 16.0;
  static const shadowBlur = 24.0;
  static const shadowAlpha = 0.3;
  static const buttonGap = 48.0;
  static const backgroundAnimationDuration = Duration(milliseconds: 650);
  static const imageFadeDuration = Duration(milliseconds: 650);
  static const scaleAnimationDuration = Duration(milliseconds: 400);
  static const maximumPaletteColorCount = 16;
  static const shimmerDuration = Duration(milliseconds: 1200);
  static const spinnerDelayDuration = Duration(milliseconds: 800);
  static const spinnerFadeDuration = Duration(milliseconds: 300);
  static const minTapTarget = 48.0;
  static const pressScaleDuration = Duration(milliseconds: 120);
}
