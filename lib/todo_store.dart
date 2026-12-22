// 날짜별 할 일을 메모리에 보관하는 클래스.
// Flutter 위젯과 분리해 두어 단위 테스트로 바로 확인할 수 있다.

const List<String> todoCategories = ['과제', '공부', '기타'];

class TodoItem {
  TodoItem({required this.title, this.isDone = false});

  String title;
  bool isDone;
}

class TodoStore {
  final Map<DateTime, Map<String, List<TodoItem>>> _events = {};

  // 시, 분, 초와 시간대가 달라도 같은 날짜면 같은 키가 되게 한다.
  static DateTime dayKey(DateTime day) =>
      DateTime(day.year, day.month, day.day);

  // 해당 날짜의 카테고리별 목록을 꺼낸다. 없으면 빈 맵을 돌려준다.
  Map<String, List<TodoItem>> peek(DateTime day) {
    return _events[dayKey(day)] ?? const <String, List<TodoItem>>{};
  }

  // 해당 날짜의 카테고리별 목록을 만들고 돌려준다.
  Map<String, List<TodoItem>> dayOf(DateTime day) {
    return _events.putIfAbsent(dayKey(day), () {
      return {
        for (final category in todoCategories) category: <TodoItem>[],
      };
    });
  }

  List<TodoItem> itemsOf(DateTime day, String category) {
    return peek(day)[category] ?? const <TodoItem>[];
  }

  // 할 일을 추가한다. 앞뒤 공백은 지우고, 빈 제목이나 모르는 카테고리는 넣지 않는다.
  bool add(DateTime day, String category, String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty || !todoCategories.contains(category)) {
      return false;
    }
    dayOf(day)[category]!.add(TodoItem(title: trimmed));
    return true;
  }

  bool toggle(DateTime day, String category, int index) {
    final items = peek(day)[category];
    if (items == null || index < 0 || index >= items.length) {
      return false;
    }
    items[index].isDone = !items[index].isDone;
    return true;
  }

  bool remove(DateTime day, String category, int index) {
    final items = peek(day)[category];
    if (items == null || index < 0 || index >= items.length) {
      return false;
    }
    items.removeAt(index);
    return true;
  }

  bool hasEvents(DateTime day) {
    return peek(day).values.any((items) => items.isNotEmpty);
  }

  List<String> titlesOf(DateTime day) {
    return peek(day)
        .values
        .expand((items) => items.map((item) => item.title))
        .toList();
  }

  double completionRate(DateTime day) {
    final all = peek(day).values.expand((items) => items).toList();
    if (all.isEmpty) {
      return 0.0;
    }
    final done = all.where((item) => item.isDone).length;
    return done / all.length;
  }
}
