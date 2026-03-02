final class RandomImage {
  final String url;

  const RandomImage({required this.url});

  factory RandomImage.fromJson(Map<String, dynamic> json) {
    final url = json['url'];
    if (url is! String || url.isEmpty) {
      throw FormatException('Invalid or missing "url" field', json);
    }
    return RandomImage(url: url);
  }
}
