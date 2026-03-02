import 'dart:io';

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
  const optimizedUrl =
      'https://example.com/photo.jpg?w=800&h=800&q=80&fit=crop';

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
      () => mockPalette.vibrantColor,
    ).thenReturn(PaletteColor(const Color(0xFF4488CC), 10));
    when(() => mockPalette.lightVibrantColor).thenReturn(null);
    when(() => mockPalette.darkVibrantColor).thenReturn(null);
    when(() => mockPalette.mutedColor).thenReturn(null);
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
}
