import 'package:flutter/material.dart';

import '../../../../core/constants/ui_constants.dart';
import '../../../../core/extensions/color_extensions.dart';
import 'adaptive_button.dart';

class ErrorDisplay extends StatelessWidget {
  final String message;
  final Color backgroundColor;
  final VoidCallback onRetry;

  const ErrorDisplay({
    super.key,
    required this.message,
    required this.backgroundColor,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final imageWidth = UiConstants.imageWidth(context);
    final foreground = backgroundColor.contrastingTextColor();

    return SizedBox(
      width: imageWidth,
      child: AspectRatio(
        aspectRatio: 1.0,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.cloud_off,
              size: 48,
              color: foreground.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: foreground.withValues(alpha: 0.9),
              ),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 24),
            Builder(
              builder: (context) {
                final isDark = Theme.of(context).brightness == Brightness.dark;
                return AdaptiveButton(
                  label: 'Try Again',
                  semanticsLabel: 'Try again to fetch image',
                  backgroundColor: isDark ? Colors.white : Colors.black,
                  foregroundColor: isDark ? Colors.black : Colors.white,
                  onPressed: onRetry,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
