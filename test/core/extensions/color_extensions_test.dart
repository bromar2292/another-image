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
}
