import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/recommendations_result.dart';

class RecommendetionApiService {
  RecommendetionApiService({http.Client? client, Uri? endpoint})
    : _client = client ?? http.Client(),
      _endpoint =
          endpoint ??
          Uri.parse(
            'https://www.themealdb.com/api/json/v1/1/filter.php?i=garlic',
          );

  final http.Client _client;
  final Uri _endpoint;

  Future<RecommendationsResult> getRecommendations(File image) async {
    final request = http.MultipartRequest('POST', _endpoint);

    final streamedResponse = await _client.send(request);
    final responseBody = await streamedResponse.stream.bytesToString();

    if (streamedResponse.statusCode != 200) {
      throw RecommendetionApiException(
        'Detection failed (${streamedResponse.statusCode}): $responseBody',
      );
    }

    final dynamic decoded = jsonDecode(responseBody);
    if (decoded is! Map<String, dynamic>) {
      throw const RecommendetionApiException(
        'Unexpected response format from server.',
      );
    }

    return RecommendationsResult.fromJson(decoded);
  }

  void dispose() {
    _client.close();
  }
}

class RecommendetionApiException implements Exception {
  const RecommendetionApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
