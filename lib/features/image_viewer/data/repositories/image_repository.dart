import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../../../core/constants/api_constants.dart';
import '../models/random_image.dart';

class ImageRepository {
  final http.Client _client;

  ImageRepository({http.Client? client}) : _client = client ?? http.Client();

  Future<RandomImage> fetchRandomImage() async {
    final uri = Uri.parse(
      '${ApiConstants.baseUrl}${ApiConstants.imageEndpoint}',
    );
    final http.Response response;
    try {
      response = await _client.get(uri).timeout(ApiConstants.timeout);
    } on SocketException {
      throw const SocketException('No internet connection');
    } on TimeoutException {
      throw TimeoutException('Request timed out', ApiConstants.timeout);
    }

    if (response.statusCode != 200) {
      throw HttpException('Server returned ${response.statusCode}', uri: uri);
    }

    final Map<String, dynamic> json;
    try {
      json = jsonDecode(response.body) as Map<String, dynamic>;
    } on FormatException {
      throw const FormatException('Invalid response format');
    }

    return RandomImage.fromJson(json);
  }

  Future<Uint8List> downloadImageBytes(String url) async {
    final uri = Uri.parse(url);

    final http.Response response;
    try {
      response = await _client.get(uri).timeout(ApiConstants.timeout);
    } on SocketException {
      throw const SocketException('No internet connection');
    } on TimeoutException {
      throw TimeoutException('Request timed out', ApiConstants.timeout);
    }

    if (response.statusCode != 200) {
      throw HttpException('Image returned ${response.statusCode}', uri: uri);
    }

    return response.bodyBytes;
  }

  String optimizeUrl(String url) {
    final uri = Uri.parse(url);
    return uri
        .replace(
          queryParameters: {
            ...uri.queryParameters,
            'w': '800',
            'q': '80',
            'fit': 'crop',
          },
        )
        .toString();
  }

  void close() => _client.close();
}
