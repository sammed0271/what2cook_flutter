import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/detection_result.dart';

class DetectionApiService {
  DetectionApiService({http.Client? client, Uri? endpoint})
    : _client = client ?? http.Client(),
      _endpoint = endpoint ?? Uri.parse('https://cookmate-2yk1.onrender.com/api/predict');

  final http.Client _client;
  final Uri _endpoint;

  Future<DetectionResult> detectFromImage(File image) async {
    final request = http.MultipartRequest('POST', _endpoint)
      ..files.add(await http.MultipartFile.fromPath('file', image.path));

    final streamedResponse = await _client.send(request);
    final responseBody = await streamedResponse.stream.bytesToString();

    if (streamedResponse.statusCode != 200) {
      throw DetectionApiException(
        'Detection failed (${streamedResponse.statusCode}): $responseBody',
      );
    }

    final dynamic decoded = jsonDecode(responseBody);
    if (decoded is! Map<String, dynamic>) {
      throw const DetectionApiException(
        'Unexpected response format from server.',
      );
    }

    return DetectionResult.fromJson(decoded);
  }

  void dispose() {
    _client.close();
  }
}

class DetectionApiException implements Exception {
  const DetectionApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
