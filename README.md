# todocalendar — 달력 기반 투두리스트 (Flutter)

A Flutter to-do app that keeps tasks on a monthly calendar, with the university academic calendar one tap away.

월간 달력에서 날짜를 고르고, 그날의 할 일을 `과제` / `공부` / `기타` 세 갈래로 나눠 관리하는 Flutter 앱입니다. 앱바의 학교 아이콘을 누르면 호서대학교 학사일정 페이지가 앱 안에서 바로 열립니다.

## 주요 기능

| 기능 | 설명 |
| --- | --- |
| 월간 달력 | `table_calendar` 기반. 2020-01-01 ~ 2030-12-12 범위, 한국어(`ko_KR`) 로케일, 헤더는 `2025년 3월` 형식 |
| 날짜별 할 일 | 날짜를 선택하면 `과제` / `공부` / `기타` 카테고리별 목록이 표시됨. 날짜를 처음 선택할 때 세 카테고리가 자동 생성됨 |
| 할 일 추가 | 카테고리 버튼을 누르면 해당 카테고리의 목록 페이지로 이동해 입력창(`할 일 추가`)에서 항목 추가 |
| 완료 체크 | 체크박스로 항목별 완료/미완료 토글 |
| 항목 삭제 | 목록의 휴지통 아이콘으로 삭제 |
| 달성률 | 앱바 우측에 선택한 날짜의 전체 항목 대비 완료 항목 비율을 `달성률: 66.7%` 형태로 표시 |
| 일정 있는 날 표시 | `eventLoader`로 할 일이 등록된 날짜에 점 표시 |
| 학사일정 | 앱바의 학교 아이콘 → `WebView`로 호서대학교 학사일정 페이지 로드 (JavaScript 허용) |

## 기술 스택

- **Flutter / Dart** — SDK `>=3.3.1 <4.0.0`, Material Design
- **패키지** (`pubspec.yaml`)

  | 패키지 | 버전 | 쓰임 |
  | --- | --- | --- |
  | `table_calendar` | ^3.0.6 | 월간 달력 UI, 날짜 선택/포맷 변경, 이벤트 점 표시 |
  | `webview_flutter` | ^3.0.0 | 학사일정 페이지를 앱 내부 웹뷰로 표시 |
  | `intl` | ^0.18.1 | `yyyy년 M월`, `yyyy년 M월 d일` 날짜 포맷 |
  | `flutter_localizations` | SDK | `ko_KR` 한국어 로컬라이제이션 |
  | `url_launcher` | ^6.2.6 | 선언된 의존성. `hoseo.dart`에서 `Link`를 import만 하고 실제 호출은 없음 |
  | `timezone` | ^0.8.0 | 선언된 의존성 (현재 코드에서 사용되지 않음) |
  | `cupertino_icons` | ^1.0.6 | iOS 스타일 아이콘 |

- 개발 의존성: `flutter_test`, `flutter_lints ^3.0.0`

## 폴더 구조

```
todocalendar/
├── lib/
│   ├── main.dart      # 앱 진입점, 달력 화면(MyHomePage), 카테고리별 목록 페이지(EventListPage),
│   │                  # 학사일정 웹뷰 화면(SecondPage)
│   └── hoseo.dart     # 학사일정 관련 파일 (현재는 import 선언만 있는 미구현 상태)
├── test/
│   └── widget_test.dart
├── android/           # Android 빌드 설정 (applicationId: com.example.calendar)
├── ios/               # iOS 빌드 설정 (Runner)
├── pubspec.yaml
└── analysis_options.yaml
```

## 실행

```bash
flutter pub get
flutter run
```

학사일정 화면은 호서대학교 홈페이지(`hoseo.ac.kr`)를 그대로 불러오므로 네트워크 연결이 필요합니다.

## 구현 메모 / 제한

- 할 일 데이터는 `main.dart`의 `_MyHomePageState.dailyListEvents` (`Map<DateTime, Map<String, List<Map<String, dynamic>>>>`)에만 저장됩니다. **앱을 종료하면 초기화되며, 로컬 DB나 서버 저장은 아직 없습니다.**
- 할 일의 완료 여부는 `isDone` 불리언 하나로 관리하고, 달성률은 선택한 날짜의 모든 카테고리 항목을 합쳐 계산합니다.
- 학사일정 URL은 코드에 상수로 들어 있어 학교 페이지 구조가 바뀌면 수정이 필요합니다.
- `lib/hoseo.dart`는 아직 화면 구현이 없는 파일입니다. 학사일정 화면은 `main.dart`의 `SecondPage`에 구현되어 있습니다.
