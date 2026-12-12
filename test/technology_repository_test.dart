import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:emerging_tech_radar/data/local_database.dart';
import 'package:emerging_tech_radar/data/technology_repository.dart';

void main() {
  late LocalDatabase database;
  late TechnologyRepository repository;

  setUp(() {
    database = LocalDatabase.forTesting(NativeDatabase.memory());
    repository = TechnologyRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('seeds the six starter technologies on an empty database', () async {
    await repository.initialize();

    final items = await repository.watchTechnologies().first;
    expect(items, hasLength(6));
    expect(items.map((item) => item.name), contains('الحوسبة الكمية'));
  });

  test('imports legacy bookmarks and can be safely initialized again', () async {
    await repository.initialize(
      legacySavedNames: const ['الحوسبة الكمية', 'البطاريات الصلبة'],
    );

    await repository.initialize(
      legacySavedNames: const ['الحوسبة الكمية', 'البطاريات الصلبة'],
    );

    final saved = await repository.watchSavedTechnologies().first;
    expect(saved, hasLength(2));
    expect(saved.map((item) => item.name),
        containsAll(['الحوسبة الكمية', 'البطاريات الصلبة']));
  });

  test('manages news sources locally', () async {
    final id = await repository.addSource(
      name: 'مصدر تجريبي',
      websiteUrl: 'https://example.com',
      feedUrl: 'https://example.com/feed.xml',
      category: 'تقنية',
      language: 'ar',
    );

    var sources = await repository.watchSources().first;
    expect(sources, hasLength(1));
    expect(sources.single.feedUrl, 'https://example.com/feed.xml');
    expect(sources.single.isActive, isTrue);

    await repository.setSourceActive(id, false);
    sources = await repository.watchSources().first;
    expect(sources.single.isActive, isFalse);

    await repository.deleteSource(id);
    sources = await repository.watchSources().first;
    expect(sources, isEmpty);
  });

  test('does not overwrite an existing catalogue when seeding', () async {
    await database.saveTechnology(
      TechnologiesCompanion.insert(
        name: 'تقنية مخصصة',
        category: 'اختبار',
        stage: 'بحثي',
        summary: 'سجل موجود مسبقاً.',
      ),
    );

    await repository.initialize();

    final items = await repository.watchTechnologies().first;
    expect(items, hasLength(1));
    expect(items.single.name, 'تقنية مخصصة');
  });
}
