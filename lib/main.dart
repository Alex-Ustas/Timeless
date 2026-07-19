import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'db/database_helper.dart';
import 'models/event.dart';
import 'models/event_list.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Добавим одно тестовое событие, чтобы было что видеть
  final testEvent = Event(
    title: 'Тестовое событие: проверка БД',
    date: DateTime.now(),
    color: 0xFFFF5733,
    description:
        'Это событие добавилось автоматически при первом запуске (в памяти)',
  );

  await DatabaseHelper.instance.insertEvent(testEvent);
  print('✅ Событие добавлено в память');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Timeless Calendar MVP',
      theme: ThemeData(primarySwatch: Colors.deepOrange),
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late CalendarFormat _calendarFormat;
  late EventList _events;
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  @override
  void initState() {
    super.initState();
    _calendarFormat = CalendarFormat.month;
    _events = EventList(const []);
    _loadEventsForDay(_selectedDay);
  }

  Future<void> _loadEventsForDay(DateTime day) async {
    final events = await DatabaseHelper.instance.getEventsForDate(day);
    setState(() {
      _events = EventList(events);
      _selectedDay = day;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Timeless Calendar'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showEventForm(context, null),
            tooltip: 'Добавить событие',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Календарь
              TableCalendar<Event>(
                firstDay: DateTime.utc(2024),
                lastDay: DateTime.utc(2030),
                focusedDay: _focusedDay,
                calendarFormat: _calendarFormat,
                eventLoader: (day) => _events.getEvents(day),
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                  _loadEventsForDay(selectedDay);
                },
                onFormatChanged: (format) {
                  setState(() {
                    _calendarFormat = format;
                  });
                },
                calendarStyle: CalendarStyle(outsideDaysVisible: false),
                headerStyle: HeaderStyle(
                  formatButtonVisible: true,
                  titleCentered: true,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'События на ${_selectedDay.toString().substring(0, 10)}:',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              // Список событий на выбранную дату
              SizedBox(
                height: 400, // фиксированная высота для удобства MVP
                child: _events.getEvents(_selectedDay).isEmpty
                    ? const Center(child: Text('Нет событий на эту дату'))
                    : ListView.builder(
                        itemCount: _events.getEvents(_selectedDay).length,
                        itemBuilder: (context, index) {
                          final e = _events.getEvents(_selectedDay)[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            color: Color(e.color).withOpacity(0.1),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Color(e.color),
                              ),
                              title: Text(e.title),
                              subtitle: Text(
                                '${e.date.toString().substring(0, 10)}',
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.info, size: 18),
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(e.description ?? ''),
                                    ),
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Простая форма для создания события (в диалоге)
  void _showEventForm(BuildContext context, Event? existingEvent) {
    // Сначала определяем начальные значения
    String title = existingEvent?.title ?? '';
    DateTime date = existingEvent?.date ?? DateTime.now();
    int color = existingEvent?.color ?? 0xFF4CAF50;
    String? description = existingEvent?.description;

    // Контроллеры создаём здесь, чтобы можно было менять значения
    final titleController = TextEditingController(text: title);
    final descController = TextEditingController(text: description ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Новое событие',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Название',
                  border: OutlineInputBorder(),
                ),
                controller: titleController, // используем контроллер
                onChanged: (v) => title = v, // обновляем локальную переменную
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Дата:'),
                  const SizedBox(width: 8),
                  Text(date.toString().substring(0, 10)),
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: date,
                        firstDate: DateTime.utc(2024),
                        lastDate: DateTime.utc(2030),
                      );
                      if (picked != null) setState(() => date = picked);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Цвет:'),
                  const SizedBox(width: 8),
                  Container(width: 40, height: 40, color: Color(color)),
                  IconButton(
                    icon: const Icon(Icons.color_lens),
                    onPressed: () {
                      setState(
                        () => color = Colors
                            .primaries[color % Colors.primaries.length]
                            .value,
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Описание',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                controller: descController, // используем контроллер
                onChanged: (v) => description = v,
              ),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () async {
                    final event = Event(
                      title: title.isEmpty ? 'Без названия' : title,
                      date: date,
                      color: color,
                      description: description?.isEmpty == false
                          ? description
                          : null,
                    );
                    await DatabaseHelper.instance.insertEvent(event);
                    if (mounted) {
                      Navigator.pop(ctx);
                      _loadEventsForDay(date);
                    }
                  },
                  child: const Text('Сохранить'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
