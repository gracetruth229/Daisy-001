import 'package:flutter/material.dart';

import '../models/word.dart';

class FlashcardScreen extends StatefulWidget {
  final List<Word> words;

  const FlashcardScreen({super.key, required this.words});

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  int _index = 0;
  bool _showMeaning = false;

  Word get _current => widget.words[_index];

  void _next() {
    setState(() {
      _index = (_index + 1) % widget.words.length;
      _showMeaning = false;
    });
  }

  void _prev() {
    setState(() {
      _index = (_index - 1 + widget.words.length) % widget.words.length;
      _showMeaning = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = _current;
    return Scaffold(
      appBar: AppBar(title: Text('${_index + 1} / ${widget.words.length}')),
      body: Column(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _showMeaning = !_showMeaning),
              child: Center(
                child: Card(
                  margin: const EdgeInsets.all(24),
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(w.word,
                            style: Theme.of(context).textTheme.headlineMedium),
                        const SizedBox(height: 16),
                        if (_showMeaning) ...[
                          Text(w.meaningKo ?? '번역 없음',
                              style: Theme.of(context).textTheme.titleLarge),
                          if (w.exampleEn != null) ...[
                            const SizedBox(height: 12),
                            Text(w.exampleEn!,
                                style:
                                    const TextStyle(fontStyle: FontStyle.italic)),
                          ],
                        ] else
                          const Text('탭해서 뜻 보기',
                              style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                    icon: const Icon(Icons.arrow_back), onPressed: _prev),
                IconButton(
                    icon: const Icon(Icons.arrow_forward), onPressed: _next),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
