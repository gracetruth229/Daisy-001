import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/word.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._();
  DatabaseService._();

  List<Word>? _cache;

  Future<List<Word>> getWords({int limit = 2000, int offset = 0}) async {
    _cache ??= await _load();
    return _cache!.skip(offset).take(limit).toList();
  }

  Future<List<Word>> _load() async {
    final raw = await rootBundle.loadString('assets/db/words.json');
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => Word.fromMap(e as Map<String, dynamic>))
        .toList();
  }
}
