import 'package:flutter/material.dart';

import '../models/word.dart';
import '../services/database_service.dart';
import 'flashcard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Word>> _wordsFuture;

  @override
  void initState() {
    super.initState();
    _wordsFuture = DatabaseService.instance.getWords();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('TOEIC 단어장')),
      body: FutureBuilder<List<Word>>(
        future: _wordsFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final words = snapshot.data!;
          return ListView.separated(
            itemCount: words.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final w = words[index];
              return ListTile(
                leading: SizedBox(
                    width: 48, child: Text('#${w.toeicRank ?? '-'}')),
                title: Text(w.word),
                subtitle: Text(w.meaningKo ?? '번역 없음'),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.style),
        label: const Text('플래시카드'),
        onPressed: () async {
          final words = await _wordsFuture;
          if (!context.mounted) return;
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => FlashcardScreen(words: words)),
          );
        },
      ),
    );
  }
}
