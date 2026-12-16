import 'package:flutter/material.dart';

Widget buildEmbeddedMediaPlayer({
  required String source,
  required bool isVideo,
  double? height,
}) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xFF0B0F17),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: const Color(0xFF1E293B)),
    ),
    child: Text(
      '${isVideo ? 'Video' : 'Audio'}: $source',
      style: const TextStyle(fontSize: 14, color: Color(0xFFCBD5E1)),
    ),
  );
}
