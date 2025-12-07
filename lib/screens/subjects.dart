import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:students_familiar/services/notifications.dart';
import '../state/app_state.dart';
import '../models/subject.dart';

// Сторінка предметів
class SubjectsPage extends StatelessWidget {
  const SubjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<MainAppState>();
    final secondary = Theme.of(context).secondaryHeaderColor;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 120),
              children: [
                ...app.subjects.asMap().entries.map((entry) {
                  final index = entry.key;
                  final subject = entry.value;

                  return GestureDetector(
                    onTap: () => _openSubjectEditor(context, index, subject),
                    child: Container(
                      margin:
                          const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: secondary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            subject.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          // Прогрес виконання
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: subject.progress / 100,
                              minHeight: 8,
                              color: Colors.greenAccent,
                              backgroundColor: Colors.white24,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Text(
                            "${subject.progress.toStringAsFixed(0)}%",
                            style: const TextStyle(color: Colors.white70),
                          )
                        ],
                      ),
                    ),
                  );
                }),

                // Кнопка додавання предмета
                GestureDetector(
                  onTap: () => _openSubjectEditor(context, null, null),
                  child: Container(
                    height: 60,
                    margin:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade400),
                    ),
                    child: const Center(
                      child: Icon(Icons.add, size: 26, color: Colors.black54),
                    ),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Компонент для відкриття редактора предмета
  void _openSubjectEditor(
      BuildContext context, int? index, Subject? subject) {
    final app = context.read<MainAppState>();
    final primary = Theme.of(context).primaryColor;

    TextEditingController nameCtrl =
        TextEditingController(text: subject?.name ?? "");
    TextEditingController totalCtrl = TextEditingController(
        text: subject?.totalWorks.toString() ?? "0");
    TextEditingController doneCtrl =
        TextEditingController(text: subject?.doneWorks.toString() ?? "0");

    List<String> selectedNotes = List.from(subject?.noteTitles ?? []);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          return Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: primary,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ======= Заголовок =======
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: nameCtrl,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            hintText: "Назва предмета",
                            hintStyle:
                                TextStyle(color: Colors.white70, fontSize: 20),
                          ),
                        ),
                      ),

                      GestureDetector(
                        onTap: () {
                          if (nameCtrl.text.trim().isEmpty) {
                            InAppNotifier.show(context, message: "Введіть назву предмета", bg: Colors.red, duration: Duration(seconds: 5));
                            return;
                          }

                          final newSubject = Subject(
                            name: nameCtrl.text,
                            totalWorks: int.tryParse(totalCtrl.text) ?? 0,
                            doneWorks: int.tryParse(doneCtrl.text) ?? 0,
                            noteTitles: selectedNotes,
                          );

                          if (index == null) {
                            app.addSubject(newSubject);
                            InAppNotifier.show(context, message: "Предмет створено");
                          } else {
                            app.updateSubject(index, newSubject);
                            InAppNotifier.show(context, message: "Предмет оновлено");
                          }

                          Navigator.pop(context);
                        },
                        child: _iconBtn(Icons.check),
                      ),

                      const SizedBox(width: 10),

                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: _iconBtn(Icons.close),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // ======= Кількість робіт =======
                  _fieldNumber("Кількість робіт:", totalCtrl),

                  const SizedBox(height: 12),

                  // ======= Виконано робіт =======
                  _fieldNumber("Зроблено робіт:", doneCtrl),

                  const SizedBox(height: 20),

                  // Видалення предмета
                  if (index != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () {
                          app.deleteSubject(index);
                          InAppNotifier.show(context, message: "Предмет видалено");
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.delete, color: Colors.red),
                        label: const Text("Видалити",
                            style: TextStyle(color: Colors.red)),
                      ),
                    )
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // Компонент поля для введення чисел
  Widget _fieldNumber(String label, TextEditingController ctrl) {
    return Row(
      children: [
        Text(label, style: const TextStyle(color: Colors.white)),
        const SizedBox(width: 10),
        Container(
          width: 60,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.white24,
            borderRadius: BorderRadius.circular(10),
          ),
          child: TextField(
            controller: ctrl,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(border: InputBorder.none),
          ),
        ),
      ],
    );
  }
  
  // Іконка кнопки
  Widget _iconBtn(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white70, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: Colors.white),
    );
  }
}
