// lib/models/event.dart
import 'package:flutter/material.dart';

enum EventCategory {
  work('Работа', Color(0xFFFF5733)), // оранжевый
  study('Учёба', Color(0xFF33CDFF)), // голубой
  rest('Отдых', Color(0xFF5CFF33)), // зелёный
  meeting('Встреча', Color(0xFF7030A0)), // фиолетовый
  other('Другое', Color(0xFFAAAAAA)); // серый

  final String label;
  final Color color;

  const EventCategory(this.label, this.color);
}

class Event {
  final int? id;
  final String title;
  final DateTime date;
  final TimeOfDay? startTime;
  final TimeOfDay? endTime;
  final EventCategory category;
  final String? description;

  Event({
    this.id,
    required this.title,
    required this.date,
    this.startTime,
    this.endTime,
    required this.category,
    this.description,
  });

  // Для отображения в списке (например, «14:00–15:30»)
  String get timeRangeText {
    if (startTime == null) return '';
    final start =
        '${startTime!.hour.toString().padLeft(2, '0')}:${startTime!.minute.toString().padLeft(2, '0')}';
    if (endTime == null) return start;
    final end =
        '${endTime!.hour.toString().padLeft(2, '0')}:${endTime!.minute.toString().padLeft(2, '0')}';
    return '$start–$end';
  }
}
