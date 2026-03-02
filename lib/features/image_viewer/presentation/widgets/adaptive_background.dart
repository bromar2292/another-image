import 'package:flutter/material.dart';

import '../../../../core/constants/ui_constants.dart';
import '../../../../core/extensions/color_extensions.dart';

class AdaptiveBackground extends StatelessWidget {
  final Color color;
  final Color accentColor;
  final Widget child;

  const AdaptiveBackground({
    super.key,
    required this.color,
    required this.accentColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: UiConstants.backgroundAnimationDuration,
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color, accentColor, color.darken(0.3)],
          stops: const [0.0, 0.55, 1.0],
        ),
      ),
      child: child,
    );
  }
}
