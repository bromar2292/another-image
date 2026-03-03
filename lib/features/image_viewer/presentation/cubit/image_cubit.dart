import 'dart:async';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palette_generator/palette_generator.dart';

import '../../../../core/constants/ui_constants.dart';
import '../../../../core/extensions/color_extensions.dart';
import '../../data/repositories/image_repository.dart';
import '../../domain/image_state.dart';

typedef PaletteExtractor =
    Future<PaletteGenerator> Function(
      ImageProvider imageProvider, {
      int maximumColorCount,
    });

Future<PaletteGenerator> _defaultPaletteExtractor(
  ImageProvider imageProvider, {
  int maximumColorCount = 16,
}) => PaletteGenerator.fromImageProvider(
  imageProvider,
  maximumColorCount: maximumColorCount,
);

class ImageCubit extends Cubit<ImageState> {
  final ImageRepository _repository;
  final PaletteExtractor _extractPalette;

  ImageCubit({
    required ImageRepository repository,
    PaletteExtractor? paletteExtractor,
  }) : _repository = repository,
       _extractPalette = paletteExtractor ?? _defaultPaletteExtractor,
       super(const ImageInitial());

  Future<void> fetchImage() async {
    final previousImageUrl = _currentImageUrl;
    final previousDominant = _currentDominantColor;
    final previousAccent = _currentAccentColor;

    emit(
      ImageLoading(
        previousImageUrl: previousImageUrl,
        previousDominantColor: previousDominant,
        previousAccentColor: previousAccent,
      ),
    );

    try {
      final image = await _repository.fetchRandomImage();
      final optimizedUrl = _repository.optimizeUrl(image.url);
      final errorCompleter = Completer<PaletteGenerator>();
      final provider = CachedNetworkImageProvider(
        optimizedUrl,
        errorListener: (Object error) {
          if (!errorCompleter.isCompleted) errorCompleter.completeError(error);
        },
      );
      final palette = await Future.any([
        _extractPalette(
          provider,
          maximumColorCount: UiConstants.maximumPaletteColorCount,
        ),
        errorCompleter.future,
      ]);

      final dominantColor =
          (palette.vibrantColor?.color ??
                  palette.lightVibrantColor?.color ??
                  palette.darkVibrantColor?.color ??
                  palette.mutedColor?.color ??
                  palette.dominantColor?.color ??
                  palette.colors.firstOrNull ??
                  Colors.grey)
              .ensureColorful();

      final accentColor =
          (palette.lightVibrantColor?.color ??
                  palette.mutedColor?.color ??
                  palette.darkMutedColor?.color ??
                  dominantColor.darken(0.15))
              .ensureColorful();

      emit(
        ImageLoaded(
          imageUrl: optimizedUrl,
          dominantColor: dominantColor,
          accentColor: accentColor,
        ),
      );
    } on SocketException {
      _emitError(
        'No internet connection',
        previousImageUrl,
        previousDominant,
        previousAccent,
      );
    } on TimeoutException {
      _emitError(
        'Request timed out',
        previousImageUrl,
        previousDominant,
        previousAccent,
      );
    } on HttpException {
      _emitError(
        'Something went wrong',
        previousImageUrl,
        previousDominant,
        previousAccent,
      );
    } on FormatException {
      _emitError(
        'Could not load image',
        previousImageUrl,
        previousDominant,
        previousAccent,
      );
    } catch (e) {
      _emitError(
        'Could not load image',
        previousImageUrl,
        previousDominant,
        previousAccent,
      );
    }
  }

  void _emitError(
    String message,
    String? previousImageUrl,
    Color? previousDominantColor,
    Color? previousAccentColor,
  ) {
    emit(
      ImageError(
        message,
        previousImageUrl: previousImageUrl,
        previousDominantColor: previousDominantColor,
        previousAccentColor: previousAccentColor,
      ),
    );
  }

  String? get _currentImageUrl => switch (state) {
    ImageLoaded(:final imageUrl) => imageUrl,
    ImageLoading(:final previousImageUrl) => previousImageUrl,
    ImageError(:final previousImageUrl) => previousImageUrl,
    ImageInitial() => null,
  };

  Color? get _currentDominantColor => switch (state) {
    ImageLoaded(:final dominantColor) => dominantColor,
    ImageLoading(:final previousDominantColor) => previousDominantColor,
    ImageError(:final previousDominantColor) => previousDominantColor,
    ImageInitial() => null,
  };

  Color? get _currentAccentColor => switch (state) {
    ImageLoaded(:final accentColor) => accentColor,
    ImageLoading(:final previousAccentColor) => previousAccentColor,
    ImageError(:final previousAccentColor) => previousAccentColor,
    ImageInitial() => null,
  };

  @override
  Future<void> close() {
    _repository.close();
    return super.close();
  }
}
