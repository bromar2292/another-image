import 'package:flutter/widgets.dart';

abstract final class UiConstants {
  static const imageWidthFactor = 0.8;
  static const maxImageWidth = 400.0;

  static double imageWidth(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return (screenWidth * imageWidthFactor).clamp(0.0, maxImageWidth);
  }

  static const borderRadius = 16.0;
  static const shadowBlur = 24.0;
  static const shadowAlpha = 0.3;
  static const buttonGap = 48.0;
  static const backgroundAnimationDuration = Duration(milliseconds: 650);
  static const imageFadeDuration = Duration(milliseconds: 650);
  static const scaleAnimationDuration = Duration(milliseconds: 400);
  static const maximumPaletteColorCount = 16;
  static const pulseAnimationDuration = Duration(milliseconds: 100);
  static const spinnerDelayDuration = Duration(milliseconds: 800);
  static const spinnerFadeDuration = Duration(milliseconds: 300);
  static const minTapTarget = 48.0;
  static const pressScaleDuration = Duration(milliseconds: 120);
}
