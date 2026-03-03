import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/ui_constants.dart';
import '../../domain/image_state.dart';
import '../cubit/image_cubit.dart';
import '../widgets/adaptive_background.dart';
import '../widgets/another_button.dart';
import '../widgets/error_display.dart';
import '../widgets/image_display.dart';
import '../widgets/loading_indicator.dart';

class ImageViewerScreen extends StatelessWidget {
  const ImageViewerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<ImageCubit, ImageState>(
      listener: _onStateChanged,
      child: BlocBuilder<ImageCubit, ImageState>(
        builder: (context, state) {
          final backgroundColor = _resolveBackgroundColor(context, state);
          final accentColor = _resolveAccentColor(context, state);
          final isLoading = state is ImageLoading;
          final isFullScreenError =
              state is ImageError && state.previousImageUrl == null;

          return Scaffold(
            backgroundColor: Colors.transparent,
            body: AdaptiveBackground(
              color: backgroundColor,
              accentColor: accentColor,
              child: SafeArea(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildContent(context, state, backgroundColor),
                      if (!isFullScreenError) ...[
                        const SizedBox(height: UiConstants.buttonGap),
                        AnotherButton(
                          isLoading: isLoading,
                          backgroundColor: backgroundColor,
                          onPressed: () =>
                              context.read<ImageCubit>().fetchImage(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _onStateChanged(BuildContext context, ImageState state) {
    final backgroundColor = _resolveBackgroundColor(context, state);
    final brightness = backgroundColor.computeLuminance() > 0.5
        ? Brightness.light
        : Brightness.dark;

    SystemChrome.setSystemUIOverlayStyle(
      brightness == Brightness.light
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
    );

    if (state is ImageLoading) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
    }

    if (state is ImageError && state.previousImageUrl != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.message),
          action: SnackBarAction(
            label: 'Try Again',
            onPressed: () => context.read<ImageCubit>().fetchImage(),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _buildContent(
    BuildContext context,
    ImageState state,
    Color backgroundColor,
  ) {
    return switch (state) {
      ImageInitial() => const LoadingIndicator(),
      ImageLoading(
        :final previousImageUrl,
        :final previousImageBytes,
        :final previousDominantColor,
      )
          when previousImageUrl != null && previousImageBytes != null =>
        ImageDisplay(
          imageUrl: previousImageUrl,
          imageBytes: previousImageBytes,
          dominantColor: previousDominantColor ?? backgroundColor,
          isLoading: true,
        ),
      ImageLoading() => const LoadingIndicator(),
      ImageLoaded(:final imageUrl, :final imageBytes, :final dominantColor) =>
        ImageDisplay(
          imageUrl: imageUrl,
          imageBytes: imageBytes,
          dominantColor: dominantColor,
        ),
      ImageError(
        :final previousImageUrl,
        :final previousImageBytes,
        :final previousDominantColor,
      )
          when previousImageUrl != null && previousImageBytes != null =>
        ImageDisplay(
          imageUrl: previousImageUrl,
          imageBytes: previousImageBytes,
          dominantColor: previousDominantColor ?? backgroundColor,
        ),
      ImageError(:final message) => ErrorDisplay(
        message: message,
        backgroundColor: backgroundColor,
        onRetry: () => context.read<ImageCubit>().fetchImage(),
      ),
    };
  }

  Color _resolveBackgroundColor(BuildContext context, ImageState state) {
    final defaultColor = Theme.of(context).brightness == Brightness.dark
        ? Colors.grey[900]!
        : Colors.grey[100]!;

    return switch (state) {
      ImageInitial() => defaultColor,
      ImageLoading(:final previousDominantColor) =>
        previousDominantColor ?? defaultColor,
      ImageLoaded(:final dominantColor) => dominantColor,
      ImageError(:final previousDominantColor) =>
        previousDominantColor ?? defaultColor,
    };
  }

  Color _resolveAccentColor(BuildContext context, ImageState state) {
    final defaultColor = _resolveBackgroundColor(context, state);

    return switch (state) {
      ImageInitial() => defaultColor,
      ImageLoading(:final previousAccentColor) =>
        previousAccentColor ?? defaultColor,
      ImageLoaded(:final accentColor) => accentColor,
      ImageError(:final previousAccentColor) =>
        previousAccentColor ?? defaultColor,
    };
  }
}
