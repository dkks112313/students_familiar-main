import 'package:flutter/material.dart';
import '../models/lesson.dart';
import '../models/task.dart';
import '../models/note.dart';
import '../models/subject.dart';
import '../models/app_themes.dart'; 

class MainAppState extends ChangeNotifier {
  int currentPage = 0; // Індекс поточної сторінки

  // Перейти на сторінку за індексом
  void goTo(int index) {
    currentPage = index;
    notifyListeners();
  }

  // Тема застосунку
  AppThemeStyle currentTheme = AppThemeStyle.lion;

  // Встановити тему застосунку 
  void setTheme(AppThemeStyle style) {
    currentTheme = style;
    notifyListeners();
  }

  // Отримати конфігурацію поточної теми
  AppThemeConfig get theme => appThemes[currentTheme]!;

  ThemeMode themeMode = ThemeMode.system; // Режим теми застосунку
  bool animationsEnabled = true; // Чи увімкнені анімації
  double textScale = 1.0; // Масштаб тексту

  // Встановити режим теми застосунку
  void setThemeMode(ThemeMode mode) {
    themeMode = mode;
    notifyListeners();
  }

  // Встановити чи увімкнені анімації
  void setAnimationsEnabled(bool value) {
    animationsEnabled = value;
    notifyListeners();
  }

  // Встановити масштаб тексту
  void setTextScale(double value) {
    textScale = value;
    notifyListeners();
  }

  // Скинути налаштування до стандартних
  void resetSettings() {
    themeMode = ThemeMode.system;

    animationsEnabled = true;

    textScale = 1.0;

    notifyListeners();
  }

  // Список занятть за днями тижня
  final Map<String, List<Lesson>> schedule = {
    "Mon": [],
    "Tue": [],
    "Wed": [],
    "Thu": [],
    "Fri": [],
    "Sat": [],
    "Sun": [],
  };

  // Додати заняття
  void addLesson(String day, Lesson lesson) {
    schedule[day]!.add(lesson);
    notifyListeners();
  }

  // Оновити заняття
  void updateLesson(String day, int index, Lesson updated) {
    schedule[day]![index] = updated;
    notifyListeners();
  }

  // Видалити заняття
  void deleteLesson(String day, int index) {
    schedule[day]!.removeAt(index);
    notifyListeners();
  }

  final List<Task> tasks = []; // Список завдань

  // Додати завдання
  void addTask(Task task) {
    tasks.add(task);
    notifyListeners();
  }

  // Оновити завдання
  void updateTask(Task oldTask, Task updated) {
    final index = tasks.indexOf(oldTask);
    if (index != -1) {
      tasks[index] = updated;
      notifyListeners();
    }
  }

  // Видалити завдання
  void deleteTask(Task task) {
    tasks.remove(task);
    notifyListeners();
  }

  // Отримати завдання на певну дату
  List<Task> tasksForDate(DateTime date) {
    return tasks.where((t) =>
        t.deadline.year == date.year &&
        t.deadline.month == date.month &&
        t.deadline.day == date.day
    ).toList();
  }

  final Map<String, List<Note>> notes = { }; // Список нотаток за групами

  // Додати групу нотаток
  void addGroup(String name) {
    if (!notes.containsKey(name)) {
      notes[name] = [];
      notifyListeners();
    }
  }

  // Видалити групу нотаток
  void deleteGroup(String name) {
    notes.remove(name);
    notifyListeners();
  }

  // Додати нотатку
  void addNote(String group, Note note) {
    if (notes.containsKey(group)) {
      notes[group]!.add(note);
    } else {
      notes[group] = [note];
    }
    notifyListeners();
  }

  // Оновити нотатку
  void updateNote({
    required String group,
    required int index,
    required Note updated,
  }) {
    notes[group]![index] = updated;
    notifyListeners();
  }

  // Видалити нотатку
  void deleteNote(String group, int index) {
    notes[group]!.removeAt(index);
    notifyListeners();
  }

  final List<Subject> subjects = []; // Список предметів

  // Додати предмет
  void addSubject(Subject s) {
    subjects.add(s);
    notifyListeners();
  }

  // Оновити предмет
  void updateSubject(int index, Subject s) {
    subjects[index] = s;
    notifyListeners();
  }

  // Видалити предмет
  void deleteSubject(int index) {
    subjects.removeAt(index);
    notifyListeners();
  }
}
