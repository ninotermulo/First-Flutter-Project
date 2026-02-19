import 'package:flutter_test/flutter_test.dart';
import 'package:app/main.dart';

void main() {
  testWidgets('Distance Calculator smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const DistanceApp());

    // Verify that the title is present.
    expect(find.text('Distance Calculator'), findsWidgets);

    // Verify that the origin is displayed.
    expect(find.text('Origin: SPS Compound (Soledad P. Santos)'), findsOneWidget);

    // Verify that the button is present.
    expect(find.text('Calculate Distance'), findsOneWidget);
  });
}
