import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:palette_generator/palette_generator.dart';

import 'package:aurora/features/image_viewer/data/models/random_image.dart';
import 'package:aurora/features/image_viewer/data/repositories/image_repository.dart';
import 'package:aurora/features/image_viewer/domain/image_state.dart';
import 'package:aurora/features/image_viewer/presentation/cubit/image_cubit.dart';

class MockImageRepository extends Mock implements ImageRepository {}

class MockPaletteGenerator extends Mock implements PaletteGenerator {
  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) =>
      super.toString();
}

class FakeImageProvider extends Fake implements ImageProvider {}

void main() {
  late MockImageRepository mockRepo;
  late MockPaletteGenerator mockPalette;

  const testUrl = 'https://example.com/photo.jpg';
  const optimizedUrl = 'https://example.com/photo.jpg?w=800&q=80&fit=crop';

  setUp(() {
    mockRepo = MockImageRepository();
    mockPalette = MockPaletteGenerator();
  });

  setUpAll(() {
    registerFallbackValue(FakeImageProvider());
  });

  ImageCubit buildCubit() => ImageCubit(
    repository: mockRepo,
    paletteExtractor: (_, {int maximumColorCount = 16}) async => mockPalette,
  );

  void stubSuccess() {
    when(
      () => mockRepo.fetchRandomImage(),
    ).thenAnswer((_) async => const RandomImage(url: testUrl));
    when(() => mockRepo.optimizeUrl(testUrl)).thenReturn(optimizedUrl);
    when(
      () => mockRepo.downloadImageBytes(optimizedUrl),
    ).thenAnswer((_) async => Uint8List(0));
    when(
      () => mockPalette.vibrantColor,
    ).thenReturn(PaletteColor(const Color(0xFF4488CC), 10));
    when(() => mockPalette.lightVibrantColor).thenReturn(null);
    when(() => mockPalette.darkVibrantColor).thenReturn(null);
    when(() => mockPalette.mutedColor).thenReturn(null);
    when(() => mockPalette.darkMutedColor).thenReturn(null);
    when(() => mockPalette.dominantColor).thenReturn(null);
    when(() => mockPalette.colors).thenReturn([]);
  }

  test('initial state is ImageInitial', () {
    final cubit = buildCubit();
    expect(cubit.state, isA<ImageInitial>());
    cubit.close();
  });

  blocTest<ImageCubit, ImageState>(
    'emits [ImageLoading, ImageLoaded] on success',
    build: () {
      stubSuccess();
      return buildCubit();
    },
    act: (cubit) => cubit.fetchImage(),
    expect: () => [
      isA<ImageLoading>(),
      isA<ImageLoaded>().having((s) => s.imageUrl, 'imageUrl', optimizedUrl),
    ],
  );

  blocTest<ImageCubit, ImageState>(
    'maps SocketException to "No internet connection"',
    build: () {
      when(
        () => mockRepo.fetchRandomImage(),
      ).thenThrow(const SocketException('fail'));
      return buildCubit();
    },
    act: (cubit) => cubit.fetchImage(),
    expect: () => [
      isA<ImageLoading>(),
      isA<ImageError>().having(
        (s) => s.message,
        'message',
        'No internet connection',
      ),
    ],
  );

  blocTest<ImageCubit, ImageState>(
    'maps TimeoutException to "Request timed out"',
    build: () {
      when(
        () => mockRepo.fetchRandomImage(),
      ).thenThrow(TimeoutException('timeout'));
      return buildCubit();
    },
    act: (cubit) => cubit.fetchImage(),
    expect: () => [
      isA<ImageLoading>(),
      isA<ImageError>().having(
        (s) => s.message,
        'message',
        'Request timed out',
      ),
    ],
  );

  blocTest<ImageCubit, ImageState>(
    'maps HttpException to "Something went wrong"',
    build: () {
      when(
        () => mockRepo.fetchRandomImage(),
      ).thenThrow(const HttpException('500'));
      return buildCubit();
    },
    act: (cubit) => cubit.fetchImage(),
    expect: () => [
      isA<ImageLoading>(),
      isA<ImageError>().having(
        (s) => s.message,
        'message',
        'Something went wrong',
      ),
    ],
  );

  blocTest<ImageCubit, ImageState>(
    'maps FormatException to "Could not load image"',
    build: () {
      when(
        () => mockRepo.fetchRandomImage(),
      ).thenThrow(const FormatException('bad'));
      return buildCubit();
    },
    act: (cubit) => cubit.fetchImage(),
    expect: () => [
      isA<ImageLoading>(),
      isA<ImageError>().having(
        (s) => s.message,
        'message',
        'Could not load image',
      ),
    ],
  );

  blocTest<ImageCubit, ImageState>(
    'consecutive fetch: ImageLoading carries previous URL and colors',
    build: () {
      stubSuccess();
      return buildCubit();
    },
    act: (cubit) async {
      await cubit.fetchImage();
      stubSuccess();
      cubit.fetchImage();
    },
    expect: () => [
      isA<ImageLoading>().having(
        (s) => s.previousImageUrl,
        'previousImageUrl',
        isNull,
      ),
      isA<ImageLoaded>(),
      isA<ImageLoading>().having(
        (s) => s.previousImageUrl,
        'previousImageUrl',
        optimizedUrl,
      ),
      isA<ImageLoaded>(),
    ],
  );

  blocTest<ImageCubit, ImageState>(
    'error with previous image preserves previousImageUrl',
    build: () {
      stubSuccess();
      return buildCubit();
    },
    act: (cubit) async {
      await cubit.fetchImage();
      when(
        () => mockRepo.fetchRandomImage(),
      ).thenThrow(const SocketException('fail'));
      cubit.fetchImage();
    },
    expect: () => [
      isA<ImageLoading>(),
      isA<ImageLoaded>(),
      isA<ImageLoading>(),
      isA<ImageError>().having(
        (s) => s.previousImageUrl,
        'previousImageUrl',
        optimizedUrl,
      ),
    ],
  );
}
