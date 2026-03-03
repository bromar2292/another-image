import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aurora/core/extensions/color_extensions.dart';

void main() {
  test('darken reduces lightness by given amount', () {
    const color = Color(0xFF4488CC);
    final original = HSLColor.fromColor(color);
    final darkened = HSLColor.fromColor(color.darken(0.2));

    expect(darkened.lightness, closeTo(original.lightness - 0.2, 0.01));
    expect(darkened.hue, closeTo(original.hue, 0.5));
  });

  test('contrastingTextColor returns white on dark, black on light', () {
    expect(const Color(0xFF1A1A1A).contrastingTextColor(), Colors.white);
    expect(const Color(0xFFEEEEEE).contrastingTextColor(), Colors.black);
  });

  group('ensureColorful', () {
    test('raises saturation of desaturated color to at least 0.2', () {
      const grey = Color(0xFF888888);
      final hsl = HSLColor.fromColor(grey);
      expect(hsl.saturation, lessThan(0.1));

      final result = HSLColor.fromColor(grey.ensureColorful());
      expect(result.saturation, greaterThanOrEqualTo(0.2));
    });

    test('raises lightness of near-black color to at least 0.2', () {
      final nearBlack = HSLColor.fromAHSL(1.0, 200, 0.8, 0.05).toColor();
      final result = HSLColor.fromColor(nearBlack.ensureColorful());
      expect(result.lightness, greaterThanOrEqualTo(0.2));
    });

    test('lowers lightness of near-white color to at most 0.8', () {
      final nearWhite = HSLColor.fromAHSL(1.0, 200, 0.8, 0.95).toColor();
      final result = HSLColor.fromColor(nearWhite.ensureColorful());
      expect(result.lightness, lessThanOrEqualTo(0.8));
    });

    test('passes through an already-colorful color unchanged', () {
      final colorful = HSLColor.fromAHSL(1.0, 200, 0.6, 0.5).toColor();
      expect(colorful.ensureColorful(), colorful);
    });
  });
}
