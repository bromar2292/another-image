import 'package:flutter/material.dart';

sealed class ImageState {
  const ImageState();
}

final class ImageInitial extends ImageState {
  const ImageInitial();
}

final class ImageLoading extends ImageState {
  final String? previousImageUrl;
  final Color? previousDominantColor;
  final Color? previousAccentColor;

  const ImageLoading({
    this.previousImageUrl,
    this.previousDominantColor,
    this.previousAccentColor,
  });
}

final class ImageLoaded extends ImageState {
  final String imageUrl;
  final Color dominantColor;
  final Color accentColor;

  const ImageLoaded({
    required this.imageUrl,
    required this.dominantColor,
    required this.accentColor,
  });
}

final class ImageError extends ImageState {
  final String message;
  final String? previousImageUrl;
  final Color? previousDominantColor;
  final Color? previousAccentColor;

  const ImageError(
    this.message, {
    this.previousImageUrl,
    this.previousDominantColor,
    this.previousAccentColor,
  });
}
