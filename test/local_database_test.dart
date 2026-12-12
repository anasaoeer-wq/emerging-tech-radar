import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:emerging_tech_radar/data/local_database.dart';

void main() {
  late LocalDatabase database;

  setUp(() {
    database = LocalDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test('stores and reads a technology', () async {
    await database.saveTechnology(
      TechnologiesCompanion.insert(
        name: 'الحوسبة الكمية',
        category: 'الحوسبة',
        stage: 'تجريبي',
        summary: 'معالجة مسائل متخصصة.',
        interestScore: const Value(0.91),
      ),
    );

    final items = await database.watchTechnologies().first;
    expect(items, hasLength(1));
    expect(items.single.name, 'الحوسبة الكمية');
    expect(items.single.interestScore, 0.91);
  });

  test('updates the saved state of a technology', () async {
    final id = await database.saveTechnology(
      TechnologiesCompanion.insert(
        name: 'الذكاء الاصطناعي الوكيل',
        category: 'الذكاء الاصطناعي',
        stage: 'ناشئ',
        summary: 'أنظمة تنفذ مهام متعددة الخطوات.',
      ),
    );

    await database.setTechnologySaved(id, true);

    final saved = await database.watchSavedTechnologies().first;
    expect(saved, hasLength(1));
    expect(saved.single.id, id);
    expect(saved.single.isSaved, isTrue);
  });
}
