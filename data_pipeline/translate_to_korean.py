"""
toeic_vocab.db 의 meaning_ko(한국어 뜻) 컬럼을 일괄 번역으로 채우는 스크립트

번역 엔진: Google Translate (비공식, deep-translator 패키지 - API 키/가입 불필요)
사전 설치: pip install deep-translator

주의: 단어 하나만 문맥 없이 번역하므로, 다의어는 가장 흔한 뜻으로만 번역됩니다.
      정확도가 중요하면 결과를 훑어보고 수동으로 다듬으세요.

실행: python translate_to_korean.py
"""

import sqlite3
import time
from pathlib import Path

from deep_translator import GoogleTranslator

DB_PATH = Path(__file__).parent / "toeic_vocab.db"
BATCH_SIZE = 50
SLEEP_BETWEEN_BATCHES = 1.0  # 초 단위, 과도한 요청으로 일시 차단되지 않도록


def translate_batch(translator: GoogleTranslator, words: list[str]) -> list[str | None]:
    try:
        return translator.translate_batch(words)
    except Exception:
        # 배치 전체가 실패하면 단어별로 재시도 (일부만 실패해도 나머지는 살림)
        results = []
        for w in words:
            try:
                results.append(translator.translate(w))
            except Exception:
                results.append(None)
            time.sleep(0.3)
        return results


def main():
    if not DB_PATH.exists():
        print(f"{DB_PATH} 가 없습니다. 먼저 build_toeic_db.py를 실행하세요.")
        return

    conn = sqlite3.connect(DB_PATH)
    cur = conn.cursor()
    rows = cur.execute(
        "SELECT id, word FROM words WHERE meaning_ko IS NULL ORDER BY id"
    ).fetchall()
    print(f"번역 대상: {len(rows)}개 단어")

    translator = GoogleTranslator(source="en", target="ko")

    for i in range(0, len(rows), BATCH_SIZE):
        chunk = rows[i : i + BATCH_SIZE]
        words = [w for _, w in chunk]
        translations = translate_batch(translator, words)

        for (word_id, _word), ko in zip(chunk, translations):
            if ko:
                cur.execute(
                    "UPDATE words SET meaning_ko = ? WHERE id = ?", (ko, word_id)
                )
        conn.commit()
        done = min(i + BATCH_SIZE, len(rows))
        print(f"  {done}/{len(rows)} 완료")
        time.sleep(SLEEP_BETWEEN_BATCHES)

    missing = cur.execute(
        "SELECT COUNT(*) FROM words WHERE meaning_ko IS NULL"
    ).fetchone()[0]
    print(f"완료. 번역 실패/누락: {missing}개 (다시 실행하면 이 단어들만 재시도합니다)")
    conn.close()


if __name__ == "__main__":
    main()
