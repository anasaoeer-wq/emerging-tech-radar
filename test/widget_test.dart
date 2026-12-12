// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:emerging_tech_radar/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('shows Arabic radar home screen', (tester) async {
    await tester.pumpWidget(const EmergingTechRadarApp());
    await tester.pumpAndSettle();

    expect(find.text('مرصد التقنية'), findsOneWidget);
    expect(find.text('مستقبلك يبدأ من هنا'), findsOneWidget);
  });

  testWidgets('persists a saved technology locally', (tester) async {
    await tester.pumpWidget(const EmergingTechRadarApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('استكشف التقنيات'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.bookmark_border).first);
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    expect(
      preferences.getStringList('saved_technologies'),
      contains('الحوسبة الكمية'),
    );
  });
}
