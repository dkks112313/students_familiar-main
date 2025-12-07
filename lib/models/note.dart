// Модель нотатки та групи нотаток
class NoteGroup {
  String name;
  List<Note> notes;

  NoteGroup({
    required this.name,
    required this.notes,
  });
}

class Note {
  String title;
  String content;
  String group;

  Note({
    required this.title,
    required this.content,
    required this.group,
  });
}
