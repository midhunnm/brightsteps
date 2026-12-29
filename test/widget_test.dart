
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:brightsteps/app/app.dart';
import 'package:brightsteps/features/questionnaire/data/questionnaire_data.dart';
import 'package:brightsteps/features/questionnaire/presentation/questionnaire_screen.dart';

void main() {
  testWidgets('App boots to splash', (tester) async {
    await tester.pumpWidget(const BrightStepsApp());

    expect(find.text('BrightSteps'), findsOneWidget);

    // Complete the splash screen timer.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  test('Questions are filtered correctly by age', () {
    expect(getQuestionsForAge(1).length, 11);
    expect(getQuestionsForAge(2).length, 20);
    expect(getQuestionsForAge(3).length, 29);
    expect(getQuestionsForAge(4).length, 38);
    expect(getQuestionsForAge(5).length, 50);
  });

  testWidgets('Age 4 questionnaire displays questions', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: QuestionnaireScreen(childAge: 4),
      ),
    );

    expect(find.text('Age 4 Questionnaire'), findsOneWidget);

    expect(
      find.textContaining('Does your child respond when you call their name?'),
      findsOneWidget,
    );

    expect(
      getQuestionsForAge(4).length,
      38,
    );
  });
}
