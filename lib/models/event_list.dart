// lib/models/event_list.dart
import 'event.dart';

class EventList {
  final List<Event> events;

  EventList(this.events);

  List<Event> getEvents(DateTime day) {
    final start = DateTime(day.year, day.month, day.day).millisecondsSinceEpoch;
    final end =
        DateTime(day.year, day.month, day.day + 1).millisecondsSinceEpoch - 1;

    return events.where((e) {
      final ts = e.date.millisecondsSinceEpoch;
      return ts >= start && ts <= end;
    }).toList();
  }
}
