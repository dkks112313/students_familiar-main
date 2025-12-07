import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../screens/help.dart';
import '../state/app_state.dart';
import '../widgets/bottom_bar.dart';
import 'schedule.dart';
import 'tasks.dart';
import 'notes.dart';
import 'subjects.dart';
import 'settings.dart';

// Головна сторінка застосунку
class StartPage extends StatefulWidget {
  const StartPage({super.key});

  @override
  State<StartPage> createState() => _StartPageState();
}

// Головна сторінка застосунку
class _StartPageState extends State<StartPage> {
  late String randomPhrase;

  final List<String> phrases = [
    "Йди вперед до своїх мрій",
    "Не забувай за навчання",
    "Будь самим собою",
    "Добивайся своїх цілей"
  ];

  @override
  void initState() {
    super.initState();
    _generateRandomPhrase();
  }

  // Генерація випадкової фрази для заголовка
  void _generateRandomPhrase() {
    final rand = Random();
    randomPhrase = phrases[rand.nextInt(phrases.length)];
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<MainAppState>();
    final selectedIndex = appState.currentPage;
    final barColor = Theme.of(context).primaryColor;
    
    // Сторінки застосунку
    final pages = const [
      SchedulePage(),
      TasksPage(),
      NotesPage(),
      SubjectsPage(),
      SettingsPage(),
      HelpPage()
    ];

    final page = pages[selectedIndex]; // Поточна сторінка

    return Scaffold(
      appBar: AppBar(
        title: Text(
          randomPhrase,
          style: const TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: barColor,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.menu, color: Colors.white),
            onSelected: (value) {
              switch (value) {
                case 'settings':
                  context.read<MainAppState>().goTo(4);
                  break;
                case 'help':
                  context.read<MainAppState>().goTo(5);
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'settings',
                child: Row(children: [
                  Icon(Icons.settings, color: barColor),
                  const SizedBox(width: 8),
                  Text("Налаштування"),
                ]),
              ),
               PopupMenuItem(
                value: 'help',
                child: Row(children: [
                  Icon(Icons.help, color: barColor),
                  const SizedBox(width: 8),
                  Text("Довідка"),
                ]),
              ),
            ],
          ),
        ],
      ),

      body: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: page),

          /// Нижняя панель
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: BottomBar(
              selectedIndex: selectedIndex,
              onItemSelected: (index) =>
                  context.read<MainAppState>().goTo(index),
            ),
          ),
        ],
      ),
    );
  }
}











