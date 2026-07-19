// lib/db/database_helper.dart
import '../models/event.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._init();

  final List<Event> _events = [];

  static DatabaseHelper get instance => _instance;

  DatabaseHelper._init();

  Future<void> get database async {}

  Future<int> insertEvent(Event event) async {
    _events.add(event);
    return event.id ?? _events.length;
  }

  Future<List<Event>> getEventsForDate(DateTime date) async {
    final start = DateTime(
      date.year,
      date.month,
      date.day,
    ).millisecondsSinceEpoch;
    final end =
        DateTime(date.year, date.month, date.day + 1).millisecondsSinceEpoch -
        1;

    return _events.where((e) {
      final ts = e.date.millisecondsSinceEpoch;
      return ts >= start && ts <= end;
    }).toList();
  }

  void clear() {
    _events.clear();
  }
}
