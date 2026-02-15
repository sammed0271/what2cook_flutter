import 'dart:convert';

class DetectionResult {
  const DetectionResult({
    required this.rawData,
    required this.predictedObjects,
  });

  final Map<String, dynamic> rawData;
  final List<String> predictedObjects;

  factory DetectionResult.fromJson(Map<String, dynamic> json) {
    final dynamic objects = json['predicted_objects'];

    if (objects is List) {
      return DetectionResult(
        rawData: json,
        predictedObjects: objects.map((item) => item.toString()).toList(),
      );
    }

    return DetectionResult(rawData: json, predictedObjects: const <String>[]);
  }

  String get prettyRawJson =>
      const JsonEncoder.withIndent('  ').convert(rawData);
}
