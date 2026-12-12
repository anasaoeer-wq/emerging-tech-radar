import 'package:drift/drift.dart';

import 'local_database.dart';

/// Seeds the initial catalogue and imports bookmarks from the legacy
/// SharedPreferences store without deleting the old values.
class TechnologyRepository {
  TechnologyRepository(this.database);

  final LocalDatabase database;

  static const seedTechnologies = <_SeedTechnology>[
    _SeedTechnology('الحوسبة الكمية', 'الحوسبة', 'تجريبي',
        'معالجة مسائل متخصصة باستخدام مبادئ ميكانيكا الكم.', 0.91, 'memory'),
    _SeedTechnology('الذكاء الاصطناعي الوكيل', 'الذكاء الاصطناعي', 'ناشئ',
        'أنظمة تنفذ مهام متعددة الخطوات مع إشراف بشري.', 0.96, 'smart_toy'),
    _SeedTechnology('واجهات الدماغ والحاسوب', 'الصحة والتقنية', 'بحثي',
        'ربط الإشارات العصبية بالأنظمة الرقمية.', 0.78, 'psychology'),
    _SeedTechnology('التوائم الرقمية', 'الصناعة', 'تجاري',
        'نماذج افتراضية تحاكي أصولاً وعمليات واقعية.', 0.83, 'hub'),
    _SeedTechnology('شبكات الجيل السادس', 'الاتصالات', 'بحثي',
        'أبحاث الاتصالات اللاسلكية لما بعد الجيل الخامس.', 0.72, 'cell_tower'),
    _SeedTechnology('البطاريات الصلبة', 'الطاقة', 'ناشئ',
        'تقنيات تخزين تستخدم إلكتروليتاً صلباً.', 0.86, 'battery'),
  ];

  /// Safe to call on every launch: seed insertion happens only for an empty
  /// catalogue, while legacy bookmarks are merged idempotently by name.
  Future<void> initialize({List<String> legacySavedNames = const []}) async {
    await database.transaction(() async {
      final existing = await database.select(database.technologies).get();
      if (existing.isEmpty) {
        await database.batch((batch) {
          batch.insertAll(
            database.technologies,
            seedTechnologies.map((item) => TechnologiesCompanion.insert(
              name: item.name,
              category: item.category,
              stage: item.stage,
              summary: item.summary,
              interestScore: Value(item.interestScore),
              iconKey: Value(item.iconKey),
            )),
          );
        });
      }

      for (final name in legacySavedNames.toSet()) {
        await (database.update(database.technologies)
              ..where((technology) => technology.name.equals(name)))
            .write(const TechnologiesCompanion(isSaved: Value(true)));
      }
    });
  }

  Stream<List<Technology>> watchTechnologies() =>
      database.watchTechnologies();

  Stream<List<Technology>> watchSavedTechnologies() =>
      database.watchSavedTechnologies();

  Future<void> setSaved(int id, bool isSaved) =>
      database.setTechnologySaved(id, isSaved);
}

class _SeedTechnology {
  const _SeedTechnology(this.name, this.category, this.stage, this.summary,
      this.interestScore, this.iconKey);

  final String name;
  final String category;
  final String stage;
  final String summary;
  final double interestScore;
  final String iconKey;
}
