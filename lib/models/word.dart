class Word {
  final int id;
  final String word;
  final int? toeicRank;
  final double? sfi;
  final String? forms;
  final String? meaningKo;
  final String? exampleEn;

  Word({
    required this.id,
    required this.word,
    this.toeicRank,
    this.sfi,
    this.forms,
    this.meaningKo,
    this.exampleEn,
  });

  factory Word.fromMap(Map<String, dynamic> map) {
    return Word(
      id: map['id'] as int,
      word: map['word'] as String,
      toeicRank: map['toeic_rank'] as int?,
      sfi: (map['sfi'] as num?)?.toDouble(),
      forms: map['forms'] as String?,
      meaningKo: map['meaning_ko'] as String?,
      exampleEn: map['example_en'] as String?,
    );
  }
}
