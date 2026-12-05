import 'package:civil_lab/screens/exams_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('quiz question and answers isolate engineering text', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ExamsScreen())),
    );

    final question = tester.widget<Text>(
      find.textContaining('عتبة بسيطة').first,
    );
    expect(question.textDirection, TextDirection.rtl);
    expect(question.style?.height, 1.6);
    expect(question.data, contains('\u2066L=6m\u2069'));
    expect(question.data, contains('\u2066w=10kN/m\u2069'));

    final answer = tester.widget<Text>(find.text('30 kN').first);
    expect(answer.style?.height, 1.6);
    expect(tester.takeException(), isNull);
  });
}
