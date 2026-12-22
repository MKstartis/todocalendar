import 'package:flutter/material.dart'; // Flutter의 기본 Material 디자인 패키지
import 'package:table_calendar/table_calendar.dart'; // 테이블 캘린더 패키지
import 'package:intl/intl.dart'; // 국제화 패키지
import 'package:flutter_localizations/flutter_localizations.dart'; // 로컬라이제이션 지원 패키지
import 'package:webview_flutter/webview_flutter.dart'; // 웹뷰 패키지

import 'todo_store.dart';

void main() {
  runApp(const MyApp());
}

// 앱의 루트 위젯
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Calendar',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const MyHomePage(title: '투두리스트'), // 홈 화면 설정
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ko', 'KR'), // 한국어 지원
      ],
    );
  }
}

// 홈 페이지 StatefulWidget
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title; // 페이지 제목

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

// 홈 페이지의 상태 클래스
class _MyHomePageState extends State<MyHomePage> {
  CalendarFormat _calendarFormat = CalendarFormat.month; // 캘린더 형식 (월간 보기)
  DateTime _focusedDay = DateTime.now(); // 포커스된 날짜 (현재 날짜)
  DateTime? _selectedDay; // 선택된 날짜
  final TodoStore _store = TodoStore(); // 날짜별 할 일 저장소

  // 이벤트 제거 함수
  void _removeEvent(String category, int index) {
    final day = _selectedDay;
    if (day == null) {
      return;
    }
    if (_store.remove(day, category, index)) {
      setState(() {});
    }
  }

  // 이벤트 완료 상태 토글 함수
  void _toggleEvent(String category, int index) {
    final day = _selectedDay;
    if (day == null) {
      return;
    }
    if (_store.toggle(day, category, index)) {
      setState(() {});
    }
  }

  // 완료율 계산 함수
  double _calculateCompletionRate() {
    final day = _selectedDay;
    if (day == null) {
      return 0.0;
    }
    return _store.completionRate(day);
  }

  @override
  Widget build(BuildContext context) {
    final selectedDay = _selectedDay;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.cyan[100],
        title: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.school),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const SecondPage()), // 학사일정 페이지로 이동
                );
              },
            ),
            const SizedBox(width: 8.0),
            Text(widget.title),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(
              child: Text(
                '달성률: ${(100 * _calculateCompletionRate()).toStringAsFixed(1)}%', // 완료율 표시
                style: const TextStyle(fontSize: 16.0),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1), // 첫 번째 날짜
            lastDay: DateTime.utc(2030, 12, 12), // 마지막 날짜
            focusedDay: _focusedDay, // 포커스된 날짜
            calendarFormat: _calendarFormat, // 캘린더 형식
            selectedDayPredicate: (day) {
              return isSameDay(_selectedDay, day); // 선택된 날짜와 동일한지 확인
            },
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay; // 포커스된 날짜 업데이트
                _store.dayOf(selectedDay);
              });
            },
            onFormatChanged: (format) {
              setState(() {
                _calendarFormat = format; // 캘린더 형식 변경
              });
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay; // 포커스된 날짜 변경
            },
            locale: 'ko_KR',
            headerStyle: HeaderStyle(
              titleTextFormatter: (date, locale) =>
                  DateFormat('yyyy년 M월', locale).format(date), // 헤더 날짜 형식
            ),
            eventLoader: (day) => _store.titlesOf(day), // 이벤트 로더
          ),
          const SizedBox(height: 8.0),
          Expanded(
            child: selectedDay == null
                ? const Center(child: Text('날짜를 선택하세요')) // 날짜가 선택되지 않은 경우
                : Column(
                    children: todoCategories.map((category) {
                      final items = _store.itemsOf(selectedDay, category);
                      return Expanded(
                        child: Column(
                          children: [
                            TextButton(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => EventListPage(
                                    selectedDay: selectedDay,
                                    category: category,
                                    store: _store,
                                    onChanged: () => setState(() {}),
                                  ),
                                ),
                              ),
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.blue[100],
                              ),
                              child: Text(category,
                                  style: const TextStyle(
                                      color: Colors.black)), // 카테고리 텍스트
                            ),
                            Expanded(
                              child: ListView.builder(
                                itemCount: items.length, // 이벤트 개수
                                itemBuilder: (context, index) {
                                  final item = items[index];
                                  return ListTile(
                                    title: Text(item.title), // 이벤트 제목
                                    leading: Checkbox(
                                      value: item.isDone, // 완료 여부
                                      onChanged: (value) => _toggleEvent(
                                          category, index), // 완료 상태 토글
                                    ),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.delete),
                                      onPressed: () => _removeEvent(
                                          category, index), // 이벤트 제거
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }
}

// 이벤트 리스트 페이지
class EventListPage extends StatefulWidget {
  const EventListPage({
    super.key,
    required this.selectedDay,
    required this.category,
    required this.store,
    required this.onChanged,
  });

  final DateTime selectedDay; // 선택된 날짜
  final String category; // 이벤트의 카테고리
  final TodoStore store; // 날짜별 할 일 저장소
  final VoidCallback onChanged; // 달력 화면의 달성률과 점 표시를 갱신하는 콜백

  @override
  State<EventListPage> createState() => _EventListPageState();
}

class _EventListPageState extends State<EventListPage> {
  final TextEditingController _eventController =
      TextEditingController(); // 이벤트 입력 컨트롤러

  @override
  void dispose() {
    _eventController.dispose();
    super.dispose();
  }

  void _submitEvent() {
    if (widget.store
        .add(widget.selectedDay, widget.category, _eventController.text)) {
      _eventController.clear(); // 입력 필드 초기화
      widget.onChanged();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final events = widget.store.itemsOf(widget.selectedDay, widget.category);
    return Scaffold(
      appBar: AppBar(
        title: Text(
            '${widget.category} - ${DateFormat('yyyy년 M월 d일').format(widget.selectedDay)}'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: events.length, // 이벤트 개수
              itemBuilder: (context, index) {
                final item = events[index];
                return ListTile(
                  title: Text(item.title), // 이벤트 제목
                  leading: Checkbox(
                    value: item.isDone, // 완료 여부
                    onChanged: (value) {
                      if (widget.store
                          .toggle(widget.selectedDay, widget.category, index)) {
                        widget.onChanged();
                        setState(() {});
                      }
                    },
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () {
                      if (widget.store
                          .remove(widget.selectedDay, widget.category, index)) {
                        widget.onChanged();
                        setState(() {});
                      }
                    }, // 이벤트 제거
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _eventController, // 이벤트 입력 컨트롤러
              decoration: InputDecoration(
                labelText: '할 일 추가', // 입력 필드 레이블
                suffixIcon: IconButton(
                  icon: const Icon(Icons.add), // 추가 아이콘
                  onPressed: _submitEvent,
                ),
              ),
              onSubmitted: (_) => _submitEvent(),
            ),
          ),
        ],
      ),
    );
  }
}

// 학사일정 페이지
class SecondPage extends StatelessWidget {
  const SecondPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('학사일정'),
      ),
      body: const WebView(
        initialUrl:
            'http://www.hoseo.ac.kr/Home/Contents.mbz?action=MAPP_2405312496',
        javascriptMode: JavascriptMode.unrestricted,
      ),
    );
  }
}
