import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';

import 'package:aurora/core/constants/api_constants.dart';
import 'package:aurora/features/image_viewer/data/repositories/image_repository.dart';

class MockHttpClient extends Mock implements http.Client {}

void main() {
  late MockHttpClient mockClient;
  late ImageRepository repository;
  final apiUri = Uri.parse(
    '${ApiConstants.baseUrl}${ApiConstants.imageEndpoint}',
  );

  setUp(() {
    mockClient = MockHttpClient();
    repository = ImageRepository(client: mockClient);
  });

  setUpAll(() {
    registerFallbackValue(Uri());
  });

  test(
    'returns RandomImage on 200 and appends Unsplash params on optimize',
    () async {
      when(() => mockClient.get(apiUri)).thenAnswer(
        (_) async => http.Response('{"url": "https://example.com/photo"}', 200),
      );

      final result = await repository.fetchRandomImage();
      expect(result.url, 'https://example.com/photo');
      expect(
        repository.optimizeUrl(result.url),
        'https://example.com/photo${ApiConstants.unsplashParams}',
      );
    },
  );

  test('throws HttpException on non-200 status', () async {
    when(
      () => mockClient.get(apiUri),
    ).thenAnswer((_) async => http.Response('error', 500));
    expect(() => repository.fetchRandomImage(), throwsA(isA<HttpException>()));
  });

  test('throws SocketException on network failure', () async {
    when(
      () => mockClient.get(apiUri),
    ).thenThrow(const SocketException('No internet'));
    expect(
      () => repository.fetchRandomImage(),
      throwsA(isA<SocketException>()),
    );
  });
}
