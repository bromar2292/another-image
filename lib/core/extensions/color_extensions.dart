import 'dart:math';

import 'package:flutter/material.dart';

extension ColorExtensions on Color {
  Color darken(double amount) {
    final hsl = HSLColor.fromColor(this);
    final darkened = hsl.withLightness(
      (hsl.lightness - amount).clamp(0.0, 1.0),
    );
    return darkened.toColor();
  }

  Color contrastingTextColor() {
    final whiteLum = Colors.white.computeLuminance() + 0.05;
    final blackLum = Colors.black.computeLuminance() + 0.05;
    final bgLum = computeLuminance() + 0.05;
    final whiteContrast = max(whiteLum, bgLum) / min(whiteLum, bgLum);
    final blackContrast = max(blackLum, bgLum) / min(blackLum, bgLum);
    return whiteContrast > blackContrast ? Colors.white : Colors.black;
  }

  Color ensureColorful() {
    final hsl = HSLColor.fromColor(this);
    if (hsl.saturation < 0.1 || hsl.lightness < 0.1 || hsl.lightness > 0.9) {
      return hsl
          .withSaturation(hsl.saturation.clamp(0.2, 1.0))
          .withLightness(hsl.lightness.clamp(0.2, 0.8))
          .toColor();
    }
    return this;
  }
}
