import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ros2_kainazar/home_page.dart';
import 'package:ros2_kainazar/account_page.dart';

void main() {
  testWidgets('Cat toggles caption and keeps its bottom spacing', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    final photo = find.byType(Image);
    expect(
      tester.getBottomLeft(find.byType(Scaffold)).dy -
          tester.getBottomLeft(photo).dy,
      closeTo(42, .01),
    );
    await tester.tap(photo);
    await tester.pump();
    expect(find.text('Это котик'), findsOneWidget);
    await tester.tap(photo);
    await tester.pump();
    expect(find.text('Это моё приложение на Flutter!'), findsOneWidget);
  });
  testWidgets('Login opens the meetup form', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AccountPage()));
    await tester.tap(find.text('Зарегистрироваться'));
    await tester.pumpAndSettle();
    expect(find.text('Как вас зовут?'), findsOneWidget);
    expect(find.byType(Slider), findsOneWidget);
  });
}
