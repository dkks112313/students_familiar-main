import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:students_familiar/services/notifications.dart';
import '../state/app_state.dart';
import '../models/lesson.dart';

// Сторінка розкладу занять
class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

// Сторінка розкладу занять
class _SchedulePageState extends State<SchedulePage> {
  int selectedDayIndex = 0; // Індекс вибраного дня тижня

  // Список днів тижня
  final List<String> days = const ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];

  // Список занять на поточний день
  final List<Map<String, String>> lessons = [];

  // Висота однієї карточки заняття
  final double lessonHeight = 100;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final appState = context.watch<MainAppState>();
    final lessons = appState.schedule[days[selectedDayIndex]]!;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          _buildDaySelector(primary),
          Expanded(
            child: AnimatedSwitcher(
              duration:   const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: child,
              ),
              child: Row(
                key: ValueKey<int>(selectedDayIndex),
                children: [
                  _buildTimeline(lessons),
                  Expanded(child: _buildScheduleArea(primary, lessons)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Селектор днів тижня
  Widget _buildDaySelector(Color primary) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        height: 55,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).secondaryHeaderColor,
          borderRadius: BorderRadius.circular(10),
          ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(days.length, (i) {
            final selected = i == selectedDayIndex;
            return GestureDetector(
              onTap: () => setState(() => selectedDayIndex = i),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: selected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  days[i],
                  style: TextStyle(
                    color: selected ? primary : Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  // Ліва область з часовою шкалою
  Widget _buildTimeline(List<Lesson> lessons) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, left: 10, bottom: 95),
      child: Container(
        width: 60,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: Theme.of(context).secondaryHeaderColor,
        ),
        padding: const EdgeInsets.only(top: 45),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: lessons.map((lesson) {
            final t = "${lesson.startTime}\n${lesson.endTime}";

            return Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SizedBox(
                  height: lessonHeight,
                  child: Text(
                    t,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }


  // Область з розкладом занять
  Widget _buildScheduleArea(Color primary, List<Lesson> lessons) {
    context.read<MainAppState>();
    final dayName = days[selectedDayIndex];

    return Container(
      margin: const EdgeInsets.only(left: 10, top: 10, right: 10, bottom: 95),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: primary.withOpacity(0.6),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Stack(
        children: [
          ListView(
            children: [
              ...lessons.asMap().entries.map(
                (entry) {
                  final lesson = entry.value;
                  final index = entry.key;

                  return GestureDetector(
                    onTap: () => _openLessonEditor(lesson: lesson, index: index, day: dayName),
                    child: _buildLessonCard(lesson),
                  );
                }
              ),

              const SizedBox(height: 12),

              _buildAddButton(() {
                final dayName = days[selectedDayIndex];
                _openLessonEditor(day: dayName);
              }),
            ],
          ),
        ],
      ),
    );
  }

 // Карточка одного занятия
 Widget _buildLessonCard(Lesson lesson) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      //padding: const EdgeInsets.all(35),
      height: lessonHeight,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Text(
          lesson.title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // Кнопка добавления нового заняття
  Widget _buildAddButton(VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: lessonHeight,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Center(
          child: Icon(Icons.add, size: 30, color: Colors.black54),
        ),
      ),
    );
  }

  // Відкриття діалогу редагування/додавання заняття
  void _openLessonEditor({Lesson? lesson, int? index, required String day}) {
    final appState = context.read<MainAppState>();
    TextEditingController titleController =
        TextEditingController(text: lesson?.title ?? "");

    String selectedDay = lesson?.day ?? "Mon";
    String startTime = lesson?.startTime ?? "8:00";
    String endTime = lesson?.endTime ?? "9:30";

    showDialog(
      context: context,
      builder: (context) {
        final primary = Theme.of(context).primaryColor;

        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.all(20),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: primary,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 🔹 Заголовок и кнопки
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: titleController,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                            decoration: const InputDecoration(
                              isCollapsed: true,
                              border: InputBorder.none,
                              hintText: "Назва заняття",
                              hintStyle: TextStyle(
                                color: Colors.white70,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
            
                        Row(
                          children: [
                            _dialogIconButton(Icons.check, onTap: () {
                              if (titleController.text.trim().isEmpty) {
                                InAppNotifier.show(context, message: "Введіть назву заняття", bg: Colors.red, duration: Duration(seconds: 5));
                                return;
                              }
            
                              final newLesson = Lesson(
                                title: titleController.text,
                                day: selectedDay,
                                startTime: startTime,
                                endTime: endTime,
                              );
            
                              // 🟦 Добавить новую запись
                              if (index == null) {
                                appState.addLesson(selectedDay, newLesson);
                                InAppNotifier.show(context, message: "Заняття додано до $selectedDay");
                              } else {
                                // 🟥 РЕДАКТИРОВАНИЕ
                                final oldDay = day;
            
                                if (selectedDay != oldDay) {
                                  // Перемещение в другой день
                                  appState.schedule[oldDay]!.removeAt(index);
                                  appState.schedule[selectedDay]!.add(newLesson);
                                  appState.notifyListeners();
                                  InAppNotifier.show(context, message: "Заняття перенесено до $selectedDay");
                                } else {
                                  // Обычное редактирование
                                  appState.updateLesson(
                                      selectedDay, index, newLesson);
                                    InAppNotifier.show(context, message: "Заняття оновлено");
                                }
                              }
            
                              Navigator.pop(context);
                            }),
            
                            const SizedBox(width: 10),
            
                            _dialogIconButton(Icons.close, onTap: () {
                              Navigator.pop(context);
                            }),
                          ],
                        ),
                      ],
                    ),
            
                    const SizedBox(height: 20),
            
                    // 🔹 День недели
                    _fieldRow(
                      icon: Icons.calendar_today,
                      label: "День тижня:",
                      trailing: _dayDropdown(
                        initial: selectedDay,
                        onChanged: (v) { setState(() => selectedDay = v);}
                      ),
                    ),
            
                    const SizedBox(height: 12),
            
                    // 🔹 Время
                    Row(
                      children: [
                        const Icon(Icons.access_time, color: Colors.white70),
                        const SizedBox(width: 10),
                        const Text("Час:", style: TextStyle(color: Colors.white)),
                        const SizedBox(width: 10),
                        _timeField(startTime, onChanged: (v) { 
                          setState(() => startTime = v);
                        }),
                        const SizedBox(width: 8),
                        const Text("-", style: TextStyle(color: Colors.white)),
                        const SizedBox(width: 8),
                        _timeField(endTime, onChanged: (v) { 
                          setState(() => endTime = v);
                        }),
                      ],
                    ),
            
                    const SizedBox(height: 25),
            
                    // 🟥 КНОПКА УДАЛЕНИЯ (только при редактировании)
                    if (lesson != null)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () {
                            // Удаление
                            appState.schedule[lesson.day]!.remove(lesson);
                            appState.notifyListeners();
                            InAppNotifier.show(context, message: "Заняття видалено");
            
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.delete, color: Colors.red),
                          label: const Text(
                            "Видалити",
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          }
        );
      },
    );
  }

  // Кнопка в діалозі редагування заняття
  Widget _dialogIconButton(IconData icon, {required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 35,
        height: 35,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white70, width: 2),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  // Рядок з полем в діалозі редагування заняття
  Widget _fieldRow({ required IconData icon, required String label, required Widget trailing}) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70),
        const SizedBox(width: 10),
        Text(label, style: const TextStyle(color: Colors.white)),
        const SizedBox(width: 10),
        trailing,
      ],
    );
  }

  // Селектор дня тижня в діалозі редагування заняття
  Widget _dayDropdown({required String initial, required Function(String) onChanged}) {
    return StatefulBuilder(
      builder: (context, setState) {
        String selected = initial;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.white24,
            borderRadius: BorderRadius.circular(10),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selected,
              dropdownColor: Colors.blueGrey.shade700,
              icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
              style: const TextStyle(color: Colors.white),
              onChanged: (value) {
                if (value == null) return;
                setState(() => selected = value);
                onChanged(value);
              },
              items: days.map((d) {
                return DropdownMenuItem<String>(
                  value: d,
                  child: Text(d),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  // Поле вибору часу в діалозі редагування заняття
  Widget _timeField(String value, {required Function(String) onChanged}) {
    return GestureDetector(
      onTap: () async{
        final now = TimeOfDay.now();

        final picked = await showTimePicker(
          context: context,
          initialTime: TimeOfDay(
            hour: int.tryParse(value.split(":")[0]) ?? now.hour, 
            minute: int.tryParse(value.split(":")[1]) ?? now.minute),
        );

        if (picked != null) {
          final formatted = "${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}";
          onChanged(formatted);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white24,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(value, style: const TextStyle(color: Colors.white, fontSize: 16)),
      ),
    );
  }
}
