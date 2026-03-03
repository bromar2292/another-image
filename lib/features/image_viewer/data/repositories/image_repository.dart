import 'dart:async';
import 'dart:convert';
import 'dart:developer';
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
    log('GET $uri', name: 'ImageRepository');

    final http.Response response;
    try {
      response = await _client.get(uri).timeout(ApiConstants.timeout);
    } on SocketException catch (e) {
      log('Network error: $e', name: 'ImageRepository', error: e);
      throw const SocketException('No internet connection');
    } on TimeoutException catch (e) {
      log(
        'Timeout after ${ApiConstants.timeout}',
        name: 'ImageRepository',
        error: e,
      );
      throw TimeoutException('Request timed out', ApiConstants.timeout);
    }

    log(
      'Response ${response.statusCode}: ${response.body.length > 200 ? response.body.substring(0, 200) : response.body}',
      name: 'ImageRepository',
    );

    if (response.statusCode != 200) {
      throw HttpException('Server returned ${response.statusCode}', uri: uri);
    }

    final Map<String, dynamic> json;
    try {
      json = jsonDecode(response.body) as Map<String, dynamic>;
    } on FormatException catch (e) {
      log('JSON parse error: $e', name: 'ImageRepository', error: e);
      throw const FormatException('Invalid response format');
    }

    final image = RandomImage.fromJson(json);
    log('Parsed image URL: ${image.url}', name: 'ImageRepository');
    return image;
  }

  Future<Uint8List> downloadImageBytes(String url) async {
    final uri = Uri.parse(url);
    log('Downloading image: $uri', name: 'ImageRepository');

    final http.Response response;
    try {
      response = await _client.get(uri).timeout(ApiConstants.timeout);
    } on SocketException catch (e) {
      log(
        'Image download network error: $e',
        name: 'ImageRepository',
        error: e,
      );
      throw const SocketException('No internet connection');
    } on TimeoutException catch (e) {
      log('Image download timeout', name: 'ImageRepository', error: e);
      throw TimeoutException('Request timed out', ApiConstants.timeout);
    }

    if (response.statusCode != 200) {
      log(
        'Image download failed: ${response.statusCode}',
        name: 'ImageRepository',
      );
      throw HttpException('Image returned ${response.statusCode}', uri: uri);
    }

    log(
      'Image downloaded: ${response.bodyBytes.length} bytes',
      name: 'ImageRepository',
    );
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
