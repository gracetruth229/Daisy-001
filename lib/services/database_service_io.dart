import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/word.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._();
  DatabaseService._();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dbDir = await getApplicationDocumentsDirectory();
    final dbPath = join(dbDir.path, 'toeic_vocab.db');

    if (!await File(dbPath).exists()) {
      final data = await rootBundle.load('assets/db/toeic_vocab.db');
      final bytes =
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      await File(dbPath).writeAsBytes(bytes, flush: true);
    }

    return openDatabase(dbPath);
  }

  Future<List<Word>> getWords({int limit = 2000, int offset = 0}) async {
    final db = await database;
    final maps = await db.query(
      'words',
      orderBy: 'toeic_rank ASC',
      limit: limit,
      offset: offset,
    );
    return maps.map(Word.fromMap).toList();
  }
}
