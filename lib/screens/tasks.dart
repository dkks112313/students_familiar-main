import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/notifications.dart';
import '../state/app_state.dart';
import '../models/task.dart';

class TasksPage extends StatefulWidget { 
  const TasksPage({super.key}); 
  @override
  State<TasksPage> createState() => _TasksPageState(); 
}

class _TasksPageState extends State<TasksPage> {
  DateTime currentWeekStart = _weekStart(DateTime.now());
  Key _weekKey() => ValueKey("${currentWeekStart.day}.${currentWeekStart.month}.${currentWeekStart.year}");
  bool weekForward = true;

  static DateTime _weekStart(DateTime d) {
    return d.subtract(Duration(days: d.weekday - 1));
  }

  List<String> daysShort = ["Mon","Tue","Wed","Thu","Fri","Sat","Sun"];

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final secondary = Theme.of(context).secondaryHeaderColor;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          _buildMonthHeader(primary),
          _buildWeekSelector(primary),

          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, anim) {
                final offsetAnimation = Tween<Offset>(
                begin: weekForward ? const Offset(1,0) : const Offset(-1,0), 
                end: Offset.zero,
              ).animate(anim);
                return SlideTransition(
                  position: offsetAnimation,
                  child: child,
                );},

              child: Row(
                key: _weekKey(),
                children: List.generate(7, (i) {
                final dayDate = currentWeekStart.add(Duration(days: i));
                return Expanded(child: _buildDayColumn(secondary, i, dayDate));
                  }).toList(),
              )
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------
  // РЕДАКТОР ЗАДАЧ
  // --------------------------------------------
  void _openTaskEditor({Task? task, required DateTime oldDate}) {
    final appState = context.read<MainAppState>();

    TextEditingController titleCtrl =
        TextEditingController(text: task?.title ?? "");

    TaskPriority priority = task?.priority ?? TaskPriority.low;
    int progress = task?.progress ?? 0;

    // ВАЖНО ↓↓↓
    DateTime deadline = task?.deadline ?? oldDate;

    showDialog(
      context: context,
      builder: (context) {
        final primary = Theme.of(context).primaryColor;
        final secondary = Theme.of(context).secondaryHeaderColor;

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
                    // === ШАПКА ===
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: titleCtrl,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              hintText: "Назва задачі",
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
                              if (titleCtrl.text.trim().isEmpty) {
                                InAppNotifier.show(context, message: "Введіть назву завдання", bg: Colors.red, duration: Duration(seconds: 5));
                                return;
                              }

                              final newTask = Task(
                                title: titleCtrl.text,
                                priority: priority,
                                progress: progress,
                                deadline: deadline,
                              );

                              if (task == null) {
                                appState.addTask(newTask);
                                InAppNotifier.show(context, message: "Завдання створено");
                              } else {
                                appState.updateTask(task, newTask);
                                InAppNotifier.show(context, message: "Завдання оновлено");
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

                    // === ВИБІР ПРІОРИТЕТУ ===
                    _prioritySelector(priority, (p) {
                      setState(() => priority = p);
                    }),

                    const SizedBox(height: 12),

                    // === ВИБІР ПРОГРЕСУ ===
                    _progressSelector(secondary, progress, (v) {
                      setState(() => progress = v);
                    }),

                    const SizedBox(height: 12),

                    // === ВИБІР ДАТИ ===
                    _deadlineSelector(deadline, (d) {
                      setState(() => deadline = d);
                    }),

                    const SizedBox(height: 25),

                    // Видалення завдання
                    if (task != null)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () {
                            appState.deleteTask(task);
                            InAppNotifier.show(context, message: "Завдання видалено");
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
          },
        );
      },
    );
  }

  // Місяць заголовок
  Widget _buildMonthHeader(Color primary) {
    final monthName = "${_monthName(currentWeekStart.month)} ${currentWeekStart.year}";

    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 5),
      child: Text(
        monthName,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
    );
  }

  String _monthName(int m) {
    const names = [
      "January","February","March","April","May","June",
      "July","August","September","October","November","December"
    ];
    return names[m - 1];
  }

  // Тижневий селектор
  Widget _buildWeekSelector(Color primary) {
    final end = currentWeekStart.add(const Duration(days: 6));

    final text = "${_fmt(currentWeekStart)} — ${_fmt(end)}";

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () {
            setState(() {
              weekForward = true;
              currentWeekStart = currentWeekStart.subtract(const Duration(days: 7));
            });
          },
        ),

        Text(
          text,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),

        IconButton(
          icon: const Icon(Icons.arrow_forward_ios),
          onPressed: () {
            setState(() {
              weekForward = false;
              currentWeekStart = currentWeekStart.add(const Duration(days: 7));
            });
          },
        ),
      ],
    );
  }
  
  // Формат дати ДД/ММ
  String _fmt(DateTime d) {
    return "${d.day.toString().padLeft(2,'0')}/${d.month.toString().padLeft(2,'0')}";
  }

  // День колонки
  Widget _buildDayColumn(Color color, int dayIndex, DateTime date) {
    final appState = context.watch<MainAppState>();
    final tasksForDay = appState.tasks.where((t) =>
      t.deadline.year == date.year &&
      t.deadline.month == date.month &&
      t.deadline.day == date.day
    ).toList();

    return Container(
      margin: const EdgeInsets.only(top: 4, bottom: 95, left:1, right: 1),
      padding: const EdgeInsets.only(top: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(daysShort[dayIndex], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          Text(_fmt(date), style: const TextStyle(color: Colors.white70)),

          const SizedBox(height: 10),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  ...tasksForDay.asMap().entries.map((entry) {
                    final task = entry.value;
                    return _taskCard(task, () {
                      _openTaskEditor(task: task, oldDate: date);
                    });
                  }),

                  GestureDetector(
                    onTap: () {
                      _openTaskEditor(task: null, oldDate: date);
                    },
                    child: Container(
                      height: 60,
                      margin: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Center(
                        child: Icon(Icons.add, size: 28, color: Colors.black54),
                      ),
                    ),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  // Карточка завдання
  Widget _taskCard(Task t, VoidCallback onTap) {
    Color flagColor;
    switch (t.priority) {
      case TaskPriority.high: flagColor = Colors.red; break;
      case TaskPriority.medium: flagColor = Colors.blue; break;
      default: flagColor = Colors.green; break;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        padding: const EdgeInsets.all(10),
        height: 100,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 40,
              decoration: BoxDecoration(
                color: flagColor,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                t.title,
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
                overflow: TextOverflow.fade,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Кнопка іконки в діалозі
  Widget _dialogIconButton(IconData icon, {required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white70, width: 2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  // Селектор пріоритету
  Widget _prioritySelector(TaskPriority selected, ValueChanged<TaskPriority> onChanged) {
    Widget btn(String label, TaskPriority value, Color color) {
      final isActive = selected == value;
      return GestureDetector(
        onTap: () => onChanged(value),
        child: Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: isActive ? color : Colors.white24,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isActive ? Colors.white : Colors.white70,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        const Icon(Icons.flag, color: Colors.white70),
        const SizedBox(width: 10),
        btn("Високий", TaskPriority.high, Colors.red),
        btn("Середній", TaskPriority.medium, Colors.blue),
        btn("Низький", TaskPriority.low, Colors.green),
      ],
    );
  }

  // Селектор прогресу
  Widget _progressSelector(Color color, int progress, ValueChanged<int> onChanged) {
    return Row(
      children: [
        const Icon(Icons.bolt, color: Colors.white70),
        const SizedBox(width: 10),
        const Text("Прогрес:", style: TextStyle(color: Colors.white)),
        const SizedBox(width: 10),
        Expanded(
          child: Slider(
            activeColor: color,
            value: progress.toDouble(),
            min: 0,
            max: 100,
            divisions: 20,
            label: "$progress%",
            onChanged: (v) => onChanged(v.toInt()),
          ),
        ),
      ],
    );
  }

  // Селектор дати
  Widget _deadlineSelector(DateTime date, ValueChanged<DateTime> onChanged) {
    return Row(
      children: [
        const Icon(Icons.calendar_month, color: Colors.white70),
        const SizedBox(width: 10),
        const Text("Дата задачі:", style: TextStyle(color: Colors.white)),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: date,
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
            );
            if (picked != null) onChanged(picked);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              "${date.day.toString().padLeft(2,'0')}.${date.month.toString().padLeft(2,'0')}.${date.year}",
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}  