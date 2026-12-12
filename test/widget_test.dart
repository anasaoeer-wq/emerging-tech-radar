import 'package:flutter_test/flutter_test.dart';
import 'package:emerging_tech_radar/main.dart';

void main() {
  testWidgets('shows Arabic radar home screen', (tester) async {
    await tester.pumpWidget(const EmergingTechRadarApp());
    expect(find.text('مرصد التقنية'), findsOneWidget);
    expect(find.text('مستقبلك يبدأ من هنا'), findsOneWidget);
  });
}
