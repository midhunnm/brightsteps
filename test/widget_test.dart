
import 'package:flutter_test/flutter_test.dart';
import 'package:brightsteps/app/app.dart';

void main() {
  testWidgets('App boots to splash', (tester) async {
    await tester.pumpWidget(const BrightStepsApp());

    expect(find.text('BrightSteps'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));

    expect(find.text('BrightSteps'), findsOneWidget);
  });
}
