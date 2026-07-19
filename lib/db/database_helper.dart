import '../models/event.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._init();

  // Для MVP в браузере храним всё в памяти
  final List<Event> _events = [];

  static DatabaseHelper get instance => _instance;

  DatabaseHelper._init();

  // Заглушка: имитирует получение базы данных
  Future<void> get database async {
    // В вебе ничего не делаем — данные уже в _events
  }

  Future<int> insertEvent(Event event) async {
    // Просто добавляем в список
    _events.add(event);
    return event.id ?? _events.length; // возвращаем какой-то ID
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

  // Метод для очистки (если нужно для тестов)
  void clear() {
    _events.clear();
  }
}
