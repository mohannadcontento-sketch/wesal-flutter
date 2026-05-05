import 'package:flutter_test/flutter_test.dart';

import 'package:wesal_flutter/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const WesalApp());
    // Verify the app builds without crashing
    expect(find.byType(WesalApp), findsOneWidget);
  });
}
