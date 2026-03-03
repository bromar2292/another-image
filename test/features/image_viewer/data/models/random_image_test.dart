import 'package:flutter_test/flutter_test.dart';

import 'package:aurora/features/image_viewer/data/models/random_image.dart';

void main() {
  test('parses valid JSON', () {
    final image = RandomImage.fromJson({'url': 'https://example.com/img.jpg'});
    expect(image.url, 'https://example.com/img.jpg');
  });

  test('throws FormatException when url is missing', () {
    expect(
      () => RandomImage.fromJson(<String, dynamic>{'id': 42}),
      throwsA(isA<FormatException>()),
    );
  });

  test('throws FormatException when url is empty', () {
    expect(
      () => RandomImage.fromJson({'url': ''}),
      throwsA(isA<FormatException>()),
    );
  });
}
