// Модель предмета
class Subject {
  String name;
  int totalWorks;
  int doneWorks;
  List<String> noteTitles;

  Subject({
    required this.name,
    required this.totalWorks,
    required this.doneWorks,
    required this.noteTitles,
  });

  // Обчислюване поле для відсотка виконаних робіт
  double get progress {
    if (totalWorks == 0) return 0;
    return (doneWorks / totalWorks) * 100;
  }
}
