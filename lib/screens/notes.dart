import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:students_familiar/services/notifications.dart';
import '../state/app_state.dart';
import '../models/note.dart';

// Сторінка нотаток
class NotesPage extends StatelessWidget {
  const NotesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<MainAppState>();
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 120),
              children: [
             ...appState.notes.keys.map((groupName) {
                  return _GroupBlock(
                    group: groupName,
                    notes: appState.notes[groupName]!,
                  );
                }).toList(),

                // Кнопка "Додати розділ"
                GestureDetector(
                  onTap: () => _openGroupNameDialog(context),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.grey.shade400),
                    ),
                    child: const Center(
                      child: Icon(Icons.add, color: Colors.black54),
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

  // Відкриття діалогу для введення назви групи
  void _openGroupNameDialog(BuildContext context) {
    TextEditingController ctrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) {
        final primary = Theme.of(context).primaryColor;

        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: primary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Назва групи",
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: ctrl,
                  decoration: const InputDecoration(
                    hintText: "Група 1",
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),

                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: () {
                    if (ctrl.text.trim().isEmpty) {
                      InAppNotifier.show(context, message: "Введіть назву групи", bg: Colors.red, duration: Duration(seconds: 5));
                      return;
                    }
                    context.read<MainAppState>().addGroup(ctrl.text.trim());
                    Navigator.pop(context);
                  },
                  child: const Text("Додати"),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}

// Блок групи нотаток
class _GroupBlock extends StatelessWidget {
  final String group;
  final List<Note> notes;

  const _GroupBlock({
    required this.group,
    required this.notes,
  });

  @override
  Widget build(BuildContext context) {
    final secondary = Theme.of(context).secondaryHeaderColor;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: secondary,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            group,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ...notes.asMap().entries.map((entry) {
                final index = entry.key;
                final note = entry.value;

                return _NoteCard(
                  note: note,
                  onTap: () {
                    _openNoteEditor(
                      context,
                      groupName: group,
                      note: note,
                      index: index,
                    );
                  },
                );
              }),
            ]
          ),

          const SizedBox(height: 6),

          // Кнопка "+"
          _AddNoteButton(
            onTap: () {
              _openNoteEditor(
                context,
                groupName: group,
              );
            }
          )
        ],
      ),
    );
  }

  // Відкриття редактора нотатки
  void _openNoteEditor( BuildContext context, { required String groupName, Note? note, int? index, }) {
    final appState = context.read<MainAppState>();

    TextEditingController titleCtrl =
        TextEditingController(text: note?.title ?? "");
    TextEditingController contentCtrl =
        TextEditingController(text: note?.content ?? "");

    String selectedGroup = note?.group ?? groupName;

    showDialog(
      context: context,
      builder: (ctx) {
        final primary = Theme.of(context).primaryColor;

        return StatefulBuilder(
          builder: (ctx, setState) => Dialog(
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
                  // заголовок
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
                            hintText: "Назва нотатки",
                            hintStyle: TextStyle(
                              color: Colors.white70,
                              fontSize: 22,
                            ),
                          ),
                        ),
                      ),

                      Row(
                        children: [
                          _iconBtn(Icons.check, () {
                            if (titleCtrl.text.trim().isEmpty) {
                              InAppNotifier.show(context, message: "Введіть назву нотатки", bg: Colors.red, duration: Duration(seconds: 5));
                              return;
                            }

                            final newNote = Note(
                              title: titleCtrl.text,
                              content: contentCtrl.text,
                              group: selectedGroup,
                            );

                            if (note == null) {
                              appState.addNote(selectedGroup, newNote);
                            } else {
                              appState.updateNote(
                                group: groupName,
                                index: index!,
                                updated: newNote,
                              );
                            }

                            Navigator.pop(context);
                          }),

                          const SizedBox(width: 10),

                          _iconBtn(Icons.close, () {
                            Navigator.pop(context);
                          }),
                        ],
                      )
                    ],
                  ),

                  const SizedBox(height: 20),

                  // вибір групи
                  Row(
                    children: [
                      Text("Розділ:", style: const TextStyle(color: Colors.white)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButton<String>(
                          value: selectedGroup,
                          dropdownColor: primary,
                          underline: const SizedBox(),
                          items: appState.notes.keys.map((g) {
                            return DropdownMenuItem(
                              value: g,
                              child: Text(g, style: const TextStyle(color: Colors.white)),
                            );
                          }).toList(),
                          onChanged: (v) {
                            setState(() => selectedGroup = v!);
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // вміст нотатки
                  Container(
                    height: 200,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: TextField(
                      controller: contentCtrl,
                      maxLines: null,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: "Введіть текст нотатки...",
                        hintStyle: TextStyle(color: Colors.white70),
                      ),
                    ),
                  ),

                  // Кнопка видалення нотатки
                  if (note != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () {
                          appState.deleteNote(groupName, index!);
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.delete, color: Colors.red),
                        label: const Text("Видалити", style: TextStyle(color: Colors.red)),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Кнопка іконки в редакторі нотатки
  Widget _iconBtn(IconData icon, VoidCallback action) {
    return GestureDetector(
      onTap: action,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white70, width: 2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Colors.white),
      ),
    );
  }
}

// Кнопка додавання нотатки
class _AddNoteButton extends StatelessWidget {
  final VoidCallback onTap;

  const _AddNoteButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 60,
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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
    );
  }
}

// Карточка нотатки
class _NoteCard extends StatelessWidget {
  final Note note;
  final VoidCallback onTap;

  const _NoteCard({required this.note, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 60,
        padding: const EdgeInsets.all(10),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          note.title,
          style: const TextStyle(fontSize: 14),
          overflow: TextOverflow.fade,
        ),
      ),
    );
  }
}

