import 'package:flutter/material.dart';

import '../../models/detection_result.dart';

class ResultSection extends StatelessWidget {
  const ResultSection({super.key, required this.result});

  final DetectionResult? result;

  @override
  Widget build(BuildContext context) {
    if (result == null) {
      return Text(
        'No results yet',
        style: TextStyle(fontSize: 16, color: Colors.grey.shade800),
      );
    }

    if (result!.predictedObjects.isEmpty) {
      return Text(result!.prettyRawJson, style: const TextStyle(fontSize: 14));
    }

    return Container(
      decoration: BoxDecoration(
        color: Color(0xFFF1EFEA),
        borderRadius: BorderRadius.circular(20),
      ),
      width: double.infinity,

      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Text(
            'Results',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 12),
          _resultWrap(result!),
        ],
      ),
    );
  }

  Widget _resultWrap(DetectionResult result) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: result.predictedObjects
          .map(
            (object) => Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF2ECE3),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(object, style: const TextStyle(fontSize: 16)),
            ),
          )
          .toList(),
    );
  }
}
