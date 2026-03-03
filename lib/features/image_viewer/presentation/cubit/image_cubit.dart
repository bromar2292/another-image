import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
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
    log('fetchImage called', name: 'ImageCubit');
    final previousImageUrl = _currentImageUrl;
    final previousImageBytes = _currentImageBytes;
    final previousDominant = _currentDominantColor;
    final previousAccent = _currentAccentColor;

    emit(
      ImageLoading(
        previousImageUrl: previousImageUrl,
        previousImageBytes: previousImageBytes,
        previousDominantColor: previousDominant,
        previousAccentColor: previousAccent,
      ),
    );

    try {
      final image = await _repository.fetchRandomImage();
      final optimizedUrl = _repository.optimizeUrl(image.url);
      log('Optimized URL: $optimizedUrl', name: 'ImageCubit');

      final imageBytes = await _repository.downloadImageBytes(optimizedUrl);

      log('Extracting palette...', name: 'ImageCubit');
      final palette = await _extractPalette(
        MemoryImage(imageBytes),
        maximumColorCount: UiConstants.maximumPaletteColorCount,
      );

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

      log(
        'Palette extracted — dominant: $dominantColor, accent: $accentColor',
        name: 'ImageCubit',
      );

      emit(
        ImageLoaded(
          imageUrl: optimizedUrl,
          imageBytes: imageBytes,
          dominantColor: dominantColor,
          accentColor: accentColor,
        ),
      );
    } on SocketException catch (e, stackTrace) {
      log(
        'SocketException',
        name: 'ImageCubit',
        error: e,
        stackTrace: stackTrace,
      );
      _emitError(
        'No internet connection',
        previousImageUrl,
        previousImageBytes,
        previousDominant,
        previousAccent,
      );
    } on TimeoutException catch (e, stackTrace) {
      log(
        'TimeoutException',
        name: 'ImageCubit',
        error: e,
        stackTrace: stackTrace,
      );
      _emitError(
        'Request timed out',
        previousImageUrl,
        previousImageBytes,
        previousDominant,
        previousAccent,
      );
    } on HttpException catch (e, stackTrace) {
      log(
        'HttpException',
        name: 'ImageCubit',
        error: e,
        stackTrace: stackTrace,
      );
      _emitError(
        'Something went wrong',
        previousImageUrl,
        previousImageBytes,
        previousDominant,
        previousAccent,
      );
    } on FormatException catch (e, stackTrace) {
      log(
        'FormatException',
        name: 'ImageCubit',
        error: e,
        stackTrace: stackTrace,
      );
      _emitError(
        'Could not load image',
        previousImageUrl,
        previousImageBytes,
        previousDominant,
        previousAccent,
      );
    } catch (e, stackTrace) {
      log(
        'Unexpected error',
        name: 'ImageCubit',
        error: e,
        stackTrace: stackTrace,
      );
      _emitError(
        'Could not load image',
        previousImageUrl,
        previousImageBytes,
        previousDominant,
        previousAccent,
      );
    }
  }

  void _emitError(
    String message,
    String? previousImageUrl,
    Uint8List? previousImageBytes,
    Color? previousDominantColor,
    Color? previousAccentColor,
  ) {
    log('Emitting error: $message', name: 'ImageCubit');
    emit(
      ImageError(
        message,
        previousImageUrl: previousImageUrl,
        previousImageBytes: previousImageBytes,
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

  Uint8List? get _currentImageBytes => switch (state) {
    ImageLoaded(:final imageBytes) => imageBytes,
    ImageLoading(:final previousImageBytes) => previousImageBytes,
    ImageError(:final previousImageBytes) => previousImageBytes,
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
