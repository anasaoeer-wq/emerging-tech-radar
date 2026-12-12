import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'local_database.g.dart';

class Technologies extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  TextColumn get category => text()();
  TextColumn get stage => text()();
  TextColumn get summary => text()();
  RealColumn get interestScore => real().withDefault(const Constant(0))();
  TextColumn get iconKey => text().withDefault(const Constant('memory'))();
  BoolColumn get isSaved => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

class TechSources extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get url => text().unique()();
  TextColumn get sourceType => text().withDefault(const Constant('website'))();
  TextColumn get description => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class TechArticles extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sourceId => integer().nullable().references(TechSources, #id, onDelete: KeyAction.setNull)();
  IntColumn get technologyId => integer().nullable().references(Technologies, #id, onDelete: KeyAction.setNull)();
  TextColumn get title => text()();
  TextColumn get url => text().unique()();
  TextColumn get summary => text().nullable()();
  TextColumn get language => text().withDefault(const Constant('unknown'))();
  DateTimeColumn get publishedAt => dateTime().nullable()();
  DateTimeColumn get collectedAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get isRead => boolean().withDefault(const Constant(false))();
}

@DriftDatabase(tables: [Technologies, TechSources, TechArticles])
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase() : super(driftDatabase(name: 'emerging_tech_radar'));

  LocalDatabase.forTesting(QueryExecutor executor) : super(executor);

  @override
  int get schemaVersion => 1;

  Future<int> saveTechnology(TechnologiesCompanion technology) =>
      into(technologies).insertOnConflictUpdate(technology);

  Stream<List<Technology>> watchTechnologies() =>
      (select(technologies)..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])).watch();

  Stream<List<Technology>> watchSavedTechnologies() =>
      (select(technologies)
            ..where((t) => t.isSaved.equals(true))
            ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
          .watch();

  Future<void> setTechnologySaved(int id, bool isSaved) async {
    await (update(technologies)..where((t) => t.id.equals(id))).write(
      TechnologiesCompanion(
        isSaved: Value(isSaved),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<int> saveSource(TechSourcesCompanion source) =>
      into(techSources).insertOnConflictUpdate(source);

  Future<int> saveArticle(TechArticlesCompanion article) =>
      into(techArticles).insertOnConflictUpdate(article);

  Stream<List<TechArticle>> watchArticles({int? technologyId}) {
    final query = select(techArticles)
      ..orderBy([(a) => OrderingTerm.desc(a.publishedAt)]);
    if (technologyId != null) {
      query.where((a) => a.technologyId.equals(technologyId));
    }
    return query.watch();
  }
}
