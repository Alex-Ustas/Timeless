import 'package:flutter/material.dart';
import 'db/database_helper.dart';
import 'models/event.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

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
  List<Event> _events = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    final events = await DatabaseHelper.instance.getEventsForDate(
      DateTime.now(),
    );
    setState(() {
      _events = events;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('MVP: проверка БД')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'События на сегодня:',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (_events.isEmpty)
              const Text('Пока событий нет')
            else
              ListView.builder(
                shrinkWrap: true,
                itemCount: _events.length,
                itemBuilder: (context, index) {
                  final e = _events[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    color: Color(e.color).withOpacity(0.1),
                    child: ListTile(
                      leading: CircleAvatar(backgroundColor: Color(e.color)),
                      title: Text(e.title),
                      subtitle: Text('${e.date.toString().substring(0, 10)}'),
                      trailing: e.description != null
                          ? IconButton(
                              icon: const Icon(Icons.info, size: 18),
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(e.description!)),
                                );
                              },
                            )
                          : null,
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
