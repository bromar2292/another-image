import 'package:flutter/material.dart';

import '../../../../core/extensions/color_extensions.dart';
import 'adaptive_button.dart';

class AnotherButton extends StatelessWidget {
  final bool isLoading;
  final Color backgroundColor;
  final VoidCallback onPressed;

  const AnotherButton({
    super.key,
    required this.isLoading,
    required this.backgroundColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final buttonBg = backgroundColor.contrastingTextColor();
    final buttonFg = buttonBg == Colors.white ? Colors.black : Colors.white;

    return AdaptiveButton(
      label: 'Another',
      semanticsLabel: 'Fetch another random image',
      backgroundColor: buttonBg,
      foregroundColor: buttonFg,
      enabled: !isLoading,
      onPressed: onPressed,
    );
  }
}
