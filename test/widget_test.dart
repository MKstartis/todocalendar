import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:calendar/main.dart';

void main() {
  testWidgets('앱 첫 화면에 제목과 달성률이 보인다', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('투두리스트'), findsOneWidget);
    expect(find.text('달성률: 0.0%'), findsOneWidget);
    expect(find.text('날짜를 선택하세요'), findsOneWidget);
  });

  testWidgets('날짜를 고르고 할 일을 추가하면 목록과 달성률이 바뀐다', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('15'));
    await tester.pumpAndSettle();
    expect(find.text('날짜를 선택하세요'), findsNothing);

    await tester.tap(find.widgetWithText(TextButton, '과제'));
    await tester.pumpAndSettle();
    expect(find.textContaining('과제 -'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '운영체제 과제');
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('운영체제 과제'), findsOneWidget);

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('운영체제 과제'), findsOneWidget);
    expect(find.text('달성률: 100.0%'), findsOneWidget);
  });
}
