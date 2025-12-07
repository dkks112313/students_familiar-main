import 'package:flutter/material.dart';
import '../models/task.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';

// Віджет редактора задачі
class TaskEditor extends StatefulWidget {
  final Task? task;
  final DateTime date;

  const TaskEditor({super.key, this.task, required this.date});

  @override
  State<TaskEditor> createState() => _TaskEditorState();
}


class _TaskEditorState extends State<TaskEditor> {
  late TextEditingController titleCtrl;
  late TextEditingController subjectCtrl;
  late TextEditingController notesCtrl;

  late TaskPriority priority;
  late int progress;

  @override
  void initState() {
    super.initState();
    titleCtrl = TextEditingController(text: widget.task?.title ?? "");


    priority = widget.task?.priority ?? TaskPriority.low;
    progress = widget.task?.progress ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;

    return Material(
      color: Colors.black.withOpacity(0.4),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(20),
          margin: const EdgeInsets.symmetric(horizontal: 25),
          decoration: BoxDecoration(
            color: primary,
            borderRadius: BorderRadius.circular(22),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Заголовок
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
                          hintStyle: TextStyle(color: Colors.white70),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.close, color: Colors.white70),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Прогрес задачі
                Row(
                  children: [
                    const Text("Прогрес:", style: TextStyle(color: Colors.white)),
                    Expanded(
                      child: Slider(
                        value: progress.toDouble(),
                        min: 0,
                        max: 100,
                        divisions: 20,
                        onChanged: (v) => setState(() => progress = v.toInt()),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // Кнопка збереження
                ElevatedButton(
                  onPressed: () {
                    final app = context.read<MainAppState>();

                    final newTask = Task(
                      title: titleCtrl.text,
                      priority: priority,
                      progress: progress,
                      deadline: widget.task?.deadline ?? widget.date,
                    );

                    if (widget.task == null) {
                      app.addTask(newTask);
                    } else {
                      app.updateTask(widget.task!, newTask);
                    }

                    Navigator.pop(context);
                  },
                  child: const Text("Зберегти"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
