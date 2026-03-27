import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:f1_mate/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: F1MateApp()),
    );

    // Verify the app renders with the title
    expect(find.text('F1 Mate'), findsOneWidget);
  });
}
