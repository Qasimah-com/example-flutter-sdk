import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qasimha_checkout_example/main.dart';

void main() {
  testWidgets('renders the checkout form and the promo section', (
    tester,
  ) async {
    await tester.pumpWidget(const ExampleApp());
    expect(find.text('Pay with Qasimha'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Show promo'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Show promo'), findsOneWidget);
  });
}
