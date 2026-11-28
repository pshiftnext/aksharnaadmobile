import 'package:flutter/material.dart';

final List<List<Color>> allColorAccents = [
  const [Color(0xFFB3441D), Color(0xFFF4A340)],
  const [Color(0xFF6C3EA6), Color(0xFFE895D0)],
  const [Color(0xFF1F5C6B), Color(0xFF37D2C0)],
  const [Color(0xFF3A2E82), Color(0xFF8B7BE8)],
  [Color(0xFF3A2E82), Color(0xFF8B7BE8)], // Purple
  [Color(0xFF1565C0), Color(0xFF64B5F6)], // Blue
  [Color(0xFF00695C), Color(0xFF4DB6AC)], // Teal
  [Color(0xFF2E7D32), Color(0xFF81C784)], // Green
  [Color(0xFFEF6C00), Color(0xFFFFB74D)], // Orange
  [Color(0xFFC62828), Color(0xFFEF5350)], // Red
  [Color(0xFFAD1457), Color(0xFFF06292)], // Pink
  [Color(0xFF6A1B9A), Color(0xFFBA68C8)], // Violet
  [Color(0xFF00838F), Color(0xFF4DD0E1)], // Cyan
  [Color(0xFF4527A0), Color(0xFF9575CD)], // Indigo
  [Color(0xFF558B2F), Color(0xFFAED581)], // Lime
  [Color(0xFF4E342E), Color(0xFF8D6E63)], // Brown
  [Color(0xFF37474F), Color(0xFF78909C)], // Blue Grey
  [Color(0xFF283593), Color(0xFF7986CB)], // Deep Indigo
  [Color(0xFF006064), Color(0xFF4DD0E1)], // Deep Cyan
  [Color(0xFFBF360C), Color(0xFFFF8A65)], // Deep Orange
];

String formatDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  final seconds = duration.inSeconds.remainder(60);

  if (hours > 0) {
    return '$hours:${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}