import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apk_marketplace_tidiart/main.dart';

void main() {
  testWidgets('App boots and shows splash branding', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: TidiartApp()));

    expect(find.text('TIDIART'), findsOneWidget);
  });
}
