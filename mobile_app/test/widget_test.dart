import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chestofbooks/main.dart';
import 'package:chestofbooks/theme.dart';

void main() {
  testWidgets('shared editorial section heading renders', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(),
      home: const Scaffold(body: SectionHeading(title: 'Reader favourites')),
    ));

    expect(find.text('Reader favourites'), findsOneWidget);
  });
}
