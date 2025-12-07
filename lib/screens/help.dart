import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Сторінка допомоги з FAQ
class HelpPage extends StatefulWidget {
  const HelpPage({super.key});

  @override
  State<HelpPage> createState() => _HelpPageState();
}

// Сторінка допомоги з FAQ
class _HelpPageState extends State<HelpPage> {
  List<FaqItem> items = [];

  @override
  void initState() {
    super.initState();
    _loadFaq();
  }

  // Завантаження FAQ з JSON файлу
  Future<void> _loadFaq() async {
    final jsonString = await rootBundle.loadString('assets/faq/faq.json');
    final List data = json.decode(jsonString);

    setState(() {
      items = data
          .map((e) => FaqItem(
                question: e["question"],
                answer: e["answer"],
              ))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {    
    if (items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: ListView.builder(
        padding: const EdgeInsets.only(top: 10, bottom: 110),
        itemCount: items.length,
        itemBuilder: (_, i) {
          final item = items[i];

          return _buildFaqItem(item);
        },
      ),
    );
  }

  // Побудова віджету для одного елемента FAQ
  Widget _buildFaqItem(FaqItem item) {
    final primary = Theme.of(context).primaryColor;
    final secondary = Theme.of(context).secondaryHeaderColor;
    
    return Column(
      children: [
        GestureDetector(
          onTap: () {
            setState(() => item.expanded = !item.expanded);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    item.question,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: primary,
                    ),
                  ),
                ),
                Icon(
                  item.expanded ? Icons.remove : Icons.add,
                  size: 26,
                  color: Colors.black87,
                ),
              ],
            ),
          ),
        ),

        if (item.expanded)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 14),
            child: Text(
              item.answer,
              style: TextStyle(
                
                fontSize: 14,
                color: secondary,
              ),
            ),
          ),

        Container(
          height: 1,
          color: Colors.grey.shade300,
          margin: const EdgeInsets.symmetric(horizontal: 16),
        )
      ],
    );
  }
}

// Модель елемента FAQ
class FaqItem {
  final String question;
  final String answer;
  bool expanded;

  FaqItem({
    required this.question,
    required this.answer,
    this.expanded = false,
  });
}
