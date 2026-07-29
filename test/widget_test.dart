import 'package:flutter_test/flutter_test.dart';

import 'package:kuis_interaktif/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const QuizApp());
    await tester.pumpAndSettle();
    expect(find.text('Kuis Nusantara'), findsWidgets);
  });
}
