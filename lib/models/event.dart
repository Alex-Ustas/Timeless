import 'package:flutter/material.dart';

class Event {
  final int? id;
  final String title;
  final DateTime date;
  final TimeOfDay? startTime;
  final TimeOfDay? endTime;
  final int color;
  final String? description;

  Event({
    this.id,
    required this.title,
    required this.date,
    this.startTime,
    this.endTime,
    required this.color,
    this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'date': date.millisecondsSinceEpoch,
      // ИСПРАВЛЕНО: используем ?? 0 для защиты от null
      'start_time': (startTime?.hour ?? 0) * 60 + (startTime?.minute ?? 0),
      'end_time': (endTime?.hour ?? 0) * 60 + (endTime?.minute ?? 0),
      'color': color,
      'description': description,
    };
  }

  factory Event.fromMap(Map<String, dynamic> map) {
    return Event(
      id: map['id'],
      title: map['title'],
      date: DateTime.fromMillisecondsSinceEpoch(map['date']),
      startTime: map['start_time'] != null
          ? TimeOfDay(
              hour: (map['start_time'] ~/ 60),
              minute: (map['start_time'] % 60),
            )
          : null,
      endTime: map['end_time'] != null
          ? TimeOfDay(
              hour: (map['end_time'] ~/ 60),
              minute: (map['end_time'] % 60),
            )
          : null,
      color: map['color'],
      description: map['description'],
    );
  }
}
