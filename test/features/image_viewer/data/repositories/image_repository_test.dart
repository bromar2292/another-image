import 'dart:async';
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
    'returns RandomImage on 200 and optimizeUrl merges query params correctly',
    () async {
      when(() => mockClient.get(apiUri)).thenAnswer(
        (_) async => http.Response('{"url": "https://example.com/photo"}', 200),
      );

      final result = await repository.fetchRandomImage();
      expect(result.url, 'https://example.com/photo');

      final optimized = repository.optimizeUrl(result.url);
      final uri = Uri.parse(optimized);
      expect(uri.queryParameters['w'], '800');
      expect(uri.queryParameters['q'], '80');
      expect(uri.queryParameters['fit'], 'crop');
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

  test('throws TimeoutException on request timeout', () async {
    when(
      () => mockClient.get(apiUri),
    ).thenThrow(TimeoutException('timeout', ApiConstants.timeout));
    expect(
      () => repository.fetchRandomImage(),
      throwsA(isA<TimeoutException>()),
    );
  });

  test('throws FormatException on malformed JSON response', () async {
    when(
      () => mockClient.get(apiUri),
    ).thenAnswer((_) async => http.Response('not json{{', 200));
    expect(
      () => repository.fetchRandomImage(),
      throwsA(isA<FormatException>()),
    );
  });

  test('optimizeUrl preserves existing query params', () {
    const url = 'https://images.unsplash.com/photo-123?ixid=abc';
    final optimized = repository.optimizeUrl(url);
    final uri = Uri.parse(optimized);
    expect(uri.queryParameters['ixid'], 'abc');
    expect(uri.queryParameters['w'], '800');
    expect(uri.queryParameters['q'], '80');
    expect(uri.queryParameters['fit'], 'crop');
  });
}
