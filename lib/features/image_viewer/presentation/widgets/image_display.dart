import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/ui_constants.dart';

class ImageDisplay extends StatelessWidget {
  final String imageUrl;
  final Color dominantColor;
  final bool isLoading;

  const ImageDisplay({
    super.key,
    required this.imageUrl,
    required this.dominantColor,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final imageWidth = UiConstants.imageWidth(context);

    return Semantics(
      label: 'Random image from Unsplash',
      child: TweenAnimationBuilder<double>(
        key: ValueKey(imageUrl),
        tween: Tween(begin: 0.95, end: 1.0),
        duration: UiConstants.scaleAnimationDuration,
        curve: Curves.easeOutBack,
        builder: (context, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: AnimatedContainer(
          duration: UiConstants.backgroundAnimationDuration,
          curve: Curves.easeInOut,
          width: imageWidth,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(UiConstants.borderRadius),
            boxShadow: [
              BoxShadow(
                blurRadius: UiConstants.shadowBlur,
                color: dominantColor.withValues(alpha: UiConstants.shadowAlpha),
              ),
            ],
          ),
          child: ClipRRect(
            clipBehavior: Clip.antiAlias,
            borderRadius: BorderRadius.circular(UiConstants.borderRadius),
            child: SizedBox(
              width: imageWidth,
              height: imageWidth,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AnimatedSwitcher(
                    duration: UiConstants.imageFadeDuration,
                    child: ExcludeSemantics(
                      child: CachedNetworkImage(
                        key: ValueKey(imageUrl),
                        imageUrl: imageUrl,
                        width: imageWidth,
                        height: imageWidth,
                        fit: BoxFit.cover,
                        fadeInDuration: Duration.zero,
                        fadeOutDuration: Duration.zero,
                        errorWidget: (_, __, ___) => ColoredBox(
                          color: dominantColor.withValues(alpha: 0.3),
                          child: const Center(
                            child: Icon(
                              Icons.image_not_supported_outlined,
                              color: Colors.white54,
                              size: 40,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (isLoading) const _LoadingPulseOverlay(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadingPulseOverlay extends StatefulWidget {
  const _LoadingPulseOverlay();

  @override
  State<_LoadingPulseOverlay> createState() => _LoadingPulseOverlayState();
}

class _LoadingPulseOverlayState extends State<_LoadingPulseOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _showSpinner = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: UiConstants.shimmerDuration,
    )..repeat();
    Future.delayed(UiConstants.spinnerDelayDuration, () {
      if (mounted) setState(() => _showSpinner = true);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(-1.0 + 3.0 * _controller.value, 0.0),
                  end: Alignment(3.0 * _controller.value, 0.0),
                  colors: [
                    Colors.white.withValues(alpha: 0.0),
                    Colors.white.withValues(alpha: 0.12),
                    Colors.white.withValues(alpha: 0.0),
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            );
          },
        ),
        Center(
          child: AnimatedOpacity(
            opacity: _showSpinner ? 1.0 : 0.0,
            duration: UiConstants.spinnerFadeDuration,
            curve: Curves.easeIn,
            child: SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(
                  Colors.white.withValues(alpha: 0.8),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
