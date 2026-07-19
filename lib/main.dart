import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'db/database_helper.dart';
import 'models/event.dart';
import 'models/event_list.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final testEvent = Event(
    title: 'Тестовое событие: проверка БД',
    date: DateTime.now(),
    category: EventCategory.work,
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
  // Убрали late, сразу задаём начальные значения
  CalendarFormat _calendarFormat = CalendarFormat.month;
  EventList _events = EventList([]);
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  String _formatTime(TimeOfDay? time) {
    if (time == null) return 'Не указано';
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _loadEventsForDay(DateTime day) async {
    final events = await DatabaseHelper.instance.getEventsForDate(day);
    setState(() {
      _events = EventList(events);
      _selectedDay = day;
    });
  }

  @override
  void initState() {
    super.initState();
    // Здесь можно оставить дополнительную логику при необходимости
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Timeless Calendar'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showEventForm(context, initialDate: _selectedDay),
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
                calendarStyle: const CalendarStyle(outsideDaysVisible: false),
                headerStyle: const HeaderStyle(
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
              SizedBox(
                height: 400,
                child: _events.getEvents(_selectedDay).isEmpty
                    ? const Center(child: Text('Нет событий на эту дату'))
                    : ListView.builder(
                        itemCount: _events.getEvents(_selectedDay).length,
                        itemBuilder: (context, index) {
                          final e = _events.getEvents(_selectedDay)[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            color: e.category.color.withOpacity(0.08),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: e.category.color,
                              ),
                              title: Text(e.title),
                              subtitle: Text(
                                '${e.timeRangeText} • ${e.category.label}',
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

  void _showEventForm(BuildContext context, {DateTime? initialDate}) {
    String title = '';
    DateTime date = initialDate ?? DateTime.now();
    TimeOfDay? startTime;
    TimeOfDay? endTime;
    EventCategory category = EventCategory.other;
    String? description = '';

    final titleController = TextEditingController(text: title);
    final descController = TextEditingController(text: description ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setStateModal) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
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
                    controller: titleController,
                    onChanged: (v) => title = v,
                    autofocus: true,
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      const Text('Дата:'),
                      const SizedBox(width: 8),
                      Text(date.toString().substring(0, 10)),
                      IconButton(
                        icon: const Icon(Icons.edit, size: 18),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: date,
                            firstDate: DateTime.utc(2024),
                            lastDate: DateTime.utc(2030),
                          );
                          if (picked != null) {
                            setStateModal(() => date = picked);
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Время начала'),
                            const SizedBox(height: 4),
                            OutlinedButton.icon(
                              icon: const Icon(Icons.access_time),
                              label: Text(_formatTime(startTime)),
                              onPressed: () async {
                                final picked = await showTimePicker(
                                  context: ctx,
                                  initialTime:
                                      startTime ??
                                      const TimeOfDay(hour: 9, minute: 0),
                                );
                                if (picked != null) {
                                  setStateModal(() => startTime = picked);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Время конца'),
                            const SizedBox(height: 4),
                            OutlinedButton.icon(
                              icon: const Icon(Icons.access_time),
                              label: Text(_formatTime(endTime)),
                              onPressed: () async {
                                final picked = await showTimePicker(
                                  context: ctx,
                                  initialTime:
                                      endTime ??
                                      const TimeOfDay(hour: 17, minute: 0),
                                );
                                if (picked != null) {
                                  setStateModal(() => endTime = picked);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  DropdownButtonFormField<EventCategory>(
                    decoration: const InputDecoration(
                      labelText: 'Категория',
                      border: OutlineInputBorder(),
                    ),
                    value: category,
                    items: EventCategory.values.map((cat) {
                      return DropdownMenuItem(
                        value: cat,
                        child: Row(
                          children: [
                            Container(
                              width: 14,
                              height: 14,
                              color: cat.color,
                              margin: const EdgeInsets.only(right: 8),
                            ),
                            Text(cat.label),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (val) => setStateModal(() => category = val!),
                  ),

                  const SizedBox(height: 12),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Описание',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                    controller: descController,
                    onChanged: (v) => description = v,
                  ),
                  const SizedBox(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                        },
                        child: const Text('Отменить'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () async {
                          if (title.isEmpty) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              const SnackBar(
                                content: Text('Название обязательно'),
                              ),
                            );
                            return;
                          }
                          final event = Event(
                            title: title,
                            date: date,
                            startTime: startTime,
                            endTime: endTime,
                            category: category,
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
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
