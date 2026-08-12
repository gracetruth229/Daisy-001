"""
TOEIC Service List(TSL 1.2) CSV -> SQLite DB 변환 스크립트

입력 파일 (같은 폴더에 있어야 함):
  - TSL_12_stats.csv               (단어, 랭크, 빈도지수)
  - TSL_12_lemmatized_teaching.csv (단어의 활용형/파생형)

출처: New General Service List Project (Charles Browne, Brent Culligan)
      https://www.newgeneralservicelist.com/toeic-service-list
      (연구/교육 목적 사용 시 출처 표기 조건의 라이선스)

실행: python build_toeic_db.py
"""

import csv
import sqlite3
from pathlib import Path

BASE_DIR = Path(__file__).parent
STATS_CSV = BASE_DIR / "TSL_12_stats.csv"
FORMS_CSV = BASE_DIR / "TSL_12_lemmatized_teaching.csv"
DB_PATH = BASE_DIR / "toeic_vocab.db"


def load_word_forms(path: Path) -> dict[str, str]:
    """표제어(headword) -> '활용형1, 활용형2, ...' 매핑"""
    forms = {}
    with open(path, encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith("#"):
                continue
            parts = [p.strip() for p in line.split(",") if p.strip()]
            if not parts:
                continue
            headword, variants = parts[0], parts[1:]
            forms[headword.lower()] = ", ".join(variants)
    return forms


def build_db():
    word_forms = load_word_forms(FORMS_CSV)

    conn = sqlite3.connect(DB_PATH)
    cur = conn.cursor()
    cur.execute("DROP TABLE IF EXISTS words")
    cur.execute("""
        CREATE TABLE words (
            id INTEGER PRIMARY KEY,
            word TEXT NOT NULL UNIQUE,
            toeic_rank INTEGER,      -- 낮을수록 TOEIC 빈출
            sfi REAL,                -- Standard Frequency Index
            usefulness REAL,         -- U값 (빈도 x 범위 가중치)
            forms TEXT,              -- 활용형/파생형
            meaning_ko TEXT,         -- 추후 채울 한국어 뜻
            example_en TEXT,         -- 추후 채울 예문
            category TEXT            -- 추후 채울 파트/주제 태그
        )
    """)
    cur.execute("CREATE INDEX idx_words_rank ON words(toeic_rank)")

    def to_float(value: str) -> float | None:
        try:
            return float(value)
        except (TypeError, ValueError):
            return None  # 예: 엑셀에서 내보낸 '#N/A'

    rows = []
    with open(STATS_CSV, encoding="utf-8") as f:
        reader = csv.DictReader(f)
        for row in reader:
            word = row["Word"].strip()
            rank = int(row["TSL Rank"]) if row["TSL Rank"] else None
            sfi = to_float(row["SFI"])
            u = to_float(row["U"])
            forms = word_forms.get(word.lower(), "")
            rows.append((word, rank, sfi, u, forms))

    cur.executemany(
        "INSERT INTO words (word, toeic_rank, sfi, usefulness, forms) "
        "VALUES (?, ?, ?, ?, ?)",
        rows,
    )
    conn.commit()

    count = cur.execute("SELECT COUNT(*) FROM words").fetchone()[0]
    print(f"완료: {count}개 단어를 {DB_PATH} 에 저장했습니다.")

    print("\n샘플 (TOEIC 빈출 순 5개):")
    for w in cur.execute(
        "SELECT word, toeic_rank, forms FROM words ORDER BY toeic_rank LIMIT 5"
    ):
        print(f"  #{w[1]:>4}  {w[0]:<15} 활용형: {w[2]}")

    conn.close()


if __name__ == "__main__":
    build_db()
