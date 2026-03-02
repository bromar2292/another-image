import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/ui_constants.dart';

class AdaptiveButton extends StatefulWidget {
  final String label;
  final String semanticsLabel;
  final Color backgroundColor;
  final Color foregroundColor;
  final bool enabled;
  final VoidCallback onPressed;

  const AdaptiveButton({
    super.key,
    required this.label,
    required this.semanticsLabel,
    required this.backgroundColor,
    required this.foregroundColor,
    this.enabled = true,
    required this.onPressed,
  });

  @override
  State<AdaptiveButton> createState() => _AdaptiveButtonState();
}

class _AdaptiveButtonState extends State<AdaptiveButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final effectiveBg = widget.enabled
        ? widget.backgroundColor
        : widget.backgroundColor.withValues(alpha: 0.5);
    final effectiveFg = widget.enabled
        ? widget.foregroundColor
        : widget.foregroundColor.withValues(alpha: 0.5);

    return Semantics(
      label: widget.semanticsLabel,
      child: GestureDetector(
        onTapDown: widget.enabled
            ? (_) => setState(() => _isPressed = true)
            : null,
        onTapUp: widget.enabled
            ? (_) => setState(() => _isPressed = false)
            : null,
        onTapCancel: widget.enabled
            ? () => setState(() => _isPressed = false)
            : null,
        onTap: widget.enabled
            ? () {
                HapticFeedback.lightImpact();
                widget.onPressed();
              }
            : null,
        child: AnimatedScale(
          scale: _isPressed ? 0.95 : 1.0,
          duration: UiConstants.pressScaleDuration,
          curve: Curves.easeOut,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: UiConstants.minTapTarget,
            ),
            child: AnimatedContainer(
              duration: UiConstants.backgroundAnimationDuration,
              curve: Curves.easeInOut,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              decoration: BoxDecoration(
                color: effectiveBg,
                borderRadius: BorderRadius.circular(24),
              ),
              child: AnimatedDefaultTextStyle(
                duration: UiConstants.backgroundAnimationDuration,
                curve: Curves.easeInOut,
                style: TextStyle(
                  color: effectiveFg,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                child: Text(widget.label),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
