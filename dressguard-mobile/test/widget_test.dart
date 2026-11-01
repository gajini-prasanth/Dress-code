import 'package:flutter_test/flutter_test.dart';
import 'package:dressguard_mobile/main.dart';

void main() {
  testWidgets('App starts without crash', (WidgetTester tester) async {
    await tester.pumpWidget(const DressGuardApp());
    expect(find.byType(DressGuardApp), findsOneWidget);
  });
}
