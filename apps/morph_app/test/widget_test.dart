import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morph_app/main.dart';

void main() {
  testWidgets('MorphApp renders Home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: MorphApp()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Morph Ecosystem'), findsOneWidget);
    expect(find.text('Active Profile: Developer Mode'), findsOneWidget);
  });
}
