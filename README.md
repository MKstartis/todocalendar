# todocalendar - 달력 기반 투두리스트 (Flutter)

A Flutter to-do app that keeps tasks on a monthly calendar, with the university academic calendar one tap away.

월간 달력에서 날짜를 고르고, 그날의 할 일을 `과제` / `공부` / `기타` 세 갈래로 나눠 관리하는 Flutter 앱입니다. 앱바의 학교 아이콘을 누르면 호서대학교 학사일정 페이지가 앱 안에서 열립니다.

## 주요 기능

| 기능 | 설명 |
| --- | --- |
| 월간 달력 | `table_calendar` 기반. 2020-01-01 ~ 2030-12-12 범위, 한국어(`ko_KR`) 로케일, 헤더는 `2025년 3월` 형식 |
| 날짜별 할 일 | 날짜를 선택하면 `과제` / `공부` / `기타` 카테고리별 목록이 표시됨. 날짜를 처음 선택할 때 세 카테고리가 자동 생성됨 |
| 할 일 추가 | 카테고리 버튼을 누르면 해당 카테고리의 목록 페이지로 이동해 입력창(`할 일 추가`)에서 항목 추가. 추가, 토글, 삭제가 목록 화면과 달력 화면에 바로 반영됨 |
| 완료 체크 | 체크박스로 항목별 완료/미완료 토글 |
| 항목 삭제 | 목록의 휴지통 아이콘으로 삭제 |
| 달성률 | 앱바 우측에 선택한 날짜의 전체 항목 대비 완료 항목 비율을 `달성률: 66.7%` 형태로 표시 |
| 일정 있는 날 표시 | `eventLoader`로 할 일이 등록된 날짜에 점 표시 |
| 학사일정 | 앱바의 학교 아이콘으로 `WebView`를 열어 호서대학교 학사일정 페이지 로드 (JavaScript 허용) |

## 기술 스택

- Flutter / Dart (SDK `>=3.3.1 <4.0.0`), Material Design
- 패키지 (`pubspec.yaml`)

  | 패키지 | 버전 | 쓰임 |
  | --- | --- | --- |
  | `table_calendar` | ^3.0.6 | 월간 달력 UI, 날짜 선택/포맷 변경, 이벤트 점 표시 |
  | `webview_flutter` | ^3.0.0 | 학사일정 페이지를 앱 내부 웹뷰로 표시 |
  | `intl` | ^0.18.1 | `yyyy년 M월`, `yyyy년 M월 d일` 날짜 포맷 |
  | `flutter_localizations` | SDK | `ko_KR` 한국어 로컬라이제이션 |
  | `cupertino_icons` | ^1.0.6 | iOS 스타일 아이콘 |

- 개발 의존성: `flutter_test`, `flutter_lints ^3.0.0`

## 폴더 구조

```
todocalendar/
├── lib/
│   ├── main.dart        # 앱 진입점, 달력 화면(MyHomePage), 카테고리별 목록 페이지(EventListPage),
│   │                    # 학사일정 웹뷰 화면(SecondPage)
│   └── todo_store.dart  # 날짜별 할 일 저장소(TodoStore)와 항목 모델(TodoItem)
├── test/
│   ├── todo_store_test.dart  # 할 일 추가, 완료율, 삭제, 날짜 키 단위 테스트 6개
│   └── widget_test.dart      # 첫 화면과 할 일 추가 흐름 위젯 테스트 2개
├── android/             # Android 빌드 설정 (applicationId: com.example.calendar)
├── ios/                 # iOS 빌드 설정 (Runner)
├── pubspec.yaml
└── analysis_options.yaml
```

## 실행

```bash
flutter pub get
flutter run
flutter test
flutter analyze
```

학사일정 화면은 호서대학교 홈페이지(`hoseo.ac.kr`)를 그대로 불러오므로 네트워크 연결이 필요합니다.

## 구현 메모 / 제한

- 할 일 데이터는 `TodoStore`가 메모리에만 저장합니다. **앱을 종료하면 초기화되며, 로컬 DB나 서버 저장은 아직 없습니다.**
- 날짜 키는 `DateTime(day.year, day.month, day.day)`로 만들어 시, 분, 초와 시간대가 달라도 같은 날짜면 같은 목록을 씁니다.
- 할 일 추가 시 앞뒤 공백을 지우고 빈 제목은 무시합니다. 목록 범위를 벗어난 인덱스의 토글과 삭제도 무시합니다.
- 완료율은 선택한 날짜의 모든 카테고리 항목을 합쳐 계산합니다.
- 학사일정 URL은 코드에 상수로 들어 있어 학교 페이지 구조가 바뀌면 수정이 필요합니다.

## 日本語概要

月間カレンダーで日付を選び、その日のやることを「과제」「공부」「기타」の3カテゴリに分けて管理する Flutter 製の ToDo アプリです。項目の追加、完了チェック、削除、選択した日の達成率表示、予定がある日の点表示に対応しています。AppBar の学校アイコンから湖西大学校の学事日程をアプリ内の WebView で開けます。

保存ロジックは `lib/todo_store.dart` に分けてあり、`test/` の単体テスト6件とウィジェットテスト2件を `flutter test` で確認できます。データはメモリ上にだけ持つので、アプリを終了すると消えます。
