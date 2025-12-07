// Модель завдання
class Task {
  String title;
  TaskPriority priority;
  int progress;
  DateTime deadline;

  Task({
    required this.title,
    required this.priority,
    required this.progress,
    required this.deadline,
  });
}
// Перелік пріоритетів завдань
enum TaskPriority { low, medium, high }
