import 'package:flutter/material.dart';

import 'adaptive_button.dart';

class AnotherButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onPressed;

  const AnotherButton({
    super.key,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final buttonBg = isDark ? Colors.white : Colors.black;
    final buttonFg = isDark ? Colors.black : Colors.white;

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
