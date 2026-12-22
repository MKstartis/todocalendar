import 'package:flutter_test/flutter_test.dart';

import 'package:calendar/todo_store.dart';

void main() {
  test('빈 제목과 모르는 카테고리는 추가하지 않는다', () {
    final store = TodoStore();
    final day = DateTime(2026, 12, 22);

    expect(store.add(day, '과제', '   '), isFalse);
    expect(store.add(day, '알바', '편의점'), isFalse);
    expect(store.itemsOf(day, '과제'), isEmpty);
    expect(store.hasEvents(day), isFalse);
  });

  test('앞뒤 공백을 지우고 할 일을 추가한다', () {
    final store = TodoStore();
    final day = DateTime(2026, 12, 22);

    expect(store.add(day, '공부', '  SQL 인덱스  '), isTrue);
    expect(store.itemsOf(day, '공부').single.title, 'SQL 인덱스');
  });

  test('시간이 달라도 같은 날짜면 같은 목록을 쓴다', () {
    final store = TodoStore();

    store.add(DateTime(2026, 12, 22, 9), '과제', '보고서');
    store.add(DateTime.utc(2026, 12, 22, 23), '기타', '운동');

    expect(store.itemsOf(DateTime(2026, 12, 22), '과제').length, 1);
    expect(store.itemsOf(DateTime(2026, 12, 23), '과제'), isEmpty);
    expect(store.hasEvents(DateTime(2026, 12, 22)), isTrue);
    expect(store.titlesOf(DateTime(2026, 12, 22)), ['보고서', '운동']);
  });

  test('완료율은 완료 항목 수를 전체 항목 수로 나눈 값이다', () {
    final store = TodoStore();
    final day = DateTime(2026, 12, 22);

    expect(store.completionRate(day), 0.0);

    store.add(day, '과제', '보고서');
    store.add(day, '공부', 'SQL');
    store.add(day, '기타', '운동');
    store.toggle(day, '과제', 0);

    expect(store.completionRate(day), closeTo(1 / 3, 0.0001));
  });

  test('범위를 벗어난 인덱스는 무시한다', () {
    final store = TodoStore();
    final day = DateTime(2026, 12, 22);
    store.add(day, '과제', '보고서');

    expect(store.toggle(day, '과제', 3), isFalse);
    expect(store.remove(day, '과제', -1), isFalse);
    expect(store.itemsOf(day, '과제').length, 1);
  });

  test('삭제하면 목록에서 빠진다', () {
    final store = TodoStore();
    final day = DateTime(2026, 12, 22);
    store.add(day, '과제', '보고서');
    store.add(day, '과제', '발표');

    expect(store.remove(day, '과제', 0), isTrue);
    expect(store.titlesOf(day), ['발표']);
  });
}
