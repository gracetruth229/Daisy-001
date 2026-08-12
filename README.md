# Daisy-001 — TOEIC 단어장

Flutter로 만든 TOEIC 필수 단어 학습 앱. TOEIC 빈출 순 1,250개 단어(뜻/예문/활용형 포함)를 리스트와 플래시카드로 학습합니다.

## 데이터 출처

[New General Service List Project](https://www.newgeneralservicelist.com/toeic-service-list)의 TOEIC Service List(TSL 1.2, CC 라이선스)를 기반으로 `data_pipeline/` 스크립트가 SQLite DB를 생성하고, 각 단어를 한국어로 일괄 번역합니다.

## 실행

```
flutter pub get
flutter run -d chrome   # 웹으로 바로 확인
flutter run              # 연결된 기기/에뮬레이터에서 실행
```

## 구조

- `data_pipeline/` — 원본 CSV → SQLite DB 생성 + 한국어 번역 스크립트 (Python)
- `assets/db/` — 빌드된 `toeic_vocab.db`(모바일/데스크톱용)와 `words.json`(웹용)
- `lib/services/database_service.dart` — 플랫폼에 따라 `sqflite`(모바일/데스크톱) 또는 JSON(웹)으로 자동 분기
- `lib/screens/home_screen.dart` — TOEIC 빈출 순 단어 리스트
- `lib/screens/flashcard_screen.dart` — 탭하면 뜻/예문이 나오는 플래시카드
