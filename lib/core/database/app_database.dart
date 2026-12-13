import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class CacheEntries extends Table {
  TextColumn get cacheKey => text()();
  TextColumn get payload => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {cacheKey};
}

/// جدول المشاريع. الأعمدة المنفصلة (الاسم، الحالة، الأولوية...) تتيح البحث
/// والفلترة دون اتصال، و payload يحفظ JSON الكامل كما جاء من السيرفر حتى لا
/// نفقد أي حقل (الفريق، المنشئ...). position يحفظ ترتيب السيرفر.
@DataClassName('ProjectRow')
class ProjectRows extends Table {
  IntColumn get id => integer()();
  IntColumn get position => integer()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get priority => text()();
  TextColumn get status => text()();
  DateTimeColumn get startDate => dateTime().nullable()();
  DateTimeColumn get endDate => dateTime().nullable()();
  TextColumn get payload => text()();
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// جدول المهام المستقلة (التي ليس لها مشروع). نفس فكرة ProjectRows: أعمدة
/// للبحث والفلترة و payload يحفظ JSON الكامل.
@DataClassName('TaskRow')
class TaskRows extends Table {
  IntColumn get id => integer()();
  IntColumn get position => integer()();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  TextColumn get priority => text()();
  TextColumn get status => text()();
  DateTimeColumn get startDate => dateTime().nullable()();
  DateTimeColumn get endDate => dateTime().nullable()();
  TextColumn get payload => text()();
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [CacheEntries, ProjectRows, TaskRows])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'task_manager'));

  /// 1: جدول CacheEntries فقط. 2: إضافة جدول ProjectRows. 3: إضافة TaskRows.
  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      // قاعدة جديدة: createAll الافتراضي. قاعدة قديمة (v1): نضيف الجدول
      // الجديد فقط فلا يضيع كاش الرئيسية والأعضاء.
      onUpgrade: (migrator, from, to) async {
        if (from < 2) {
          await migrator.createTable(projectRows);
        }
        if (from < 3) {
          await migrator.createTable(taskRows);
        }
      },
    );
  }

  Future<CacheEntry?> readEntry(String key) {
    return (select(cacheEntries)..where((row) => row.cacheKey.equals(key)))
        .getSingleOrNull();
  }

  Future<void> writeEntry(String key, String payload) {
    return into(cacheEntries).insertOnConflictUpdate(
      CacheEntriesCompanion.insert(
        cacheKey: key,
        payload: payload,
        updatedAt: DateTime.now(),
      ),
    );
  }

  /// يستبدل كل المشاريع المحفوظة بالقائمة الجديدة في معاملة واحدة، فلا يرى
  /// القارئ جدولاً نصف مكتوب.
  Future<void> replaceProjects(List<ProjectRowsCompanion> rows) {
    return transaction(() async {
      await delete(projectRows).go();
      await batch((batch) => batch.insertAll(projectRows, rows));
    });
  }

  /// يقرأ المشاريع بترتيب السيرفر. كل معامل اختياري، وبلا معاملات يعيد الكل.
  /// البحث يطابق الاسم أو الوصف بلا حساسية لحالة الأحرف.
  Future<List<ProjectRow>> queryProjects({
    String? search,
    String? status,
    String? priority,
  }) {
    final text = (search ?? '').trim();
    final query = select(projectRows)
      ..where((row) {
        Expression<bool> predicate = const Constant(true);
        if (text.isNotEmpty) {
          predicate =
              predicate & (row.name.contains(text) | row.description.contains(text));
        }
        if (status != null && status.isNotEmpty) {
          predicate = predicate & row.status.equals(status);
        }
        if (priority != null && priority.isNotEmpty) {
          predicate = predicate & row.priority.equals(priority);
        }
        return predicate;
      })
      ..orderBy([(row) => OrderingTerm.asc(row.position)]);
    return query.get();
  }

  /// يستبدل كل المهام المحفوظة بالقائمة الجديدة في معاملة واحدة.
  Future<void> replaceTasks(List<TaskRowsCompanion> rows) {
    return transaction(() async {
      await delete(taskRows).go();
      await batch((batch) => batch.insertAll(taskRows, rows));
    });
  }

  /// يقرأ المهام بترتيب السيرفر. كل معامل اختياري. البحث يطابق العنوان أو
  /// الوصف.
  Future<List<TaskRow>> queryTasks({
    String? search,
    String? status,
    String? priority,
  }) {
    final text = (search ?? '').trim();
    final query = select(taskRows)
      ..where((row) {
        Expression<bool> predicate = const Constant(true);
        if (text.isNotEmpty) {
          predicate =
              predicate & (row.title.contains(text) | row.description.contains(text));
        }
        if (status != null && status.isNotEmpty) {
          predicate = predicate & row.status.equals(status);
        }
        if (priority != null && priority.isNotEmpty) {
          predicate = predicate & row.priority.equals(priority);
        }
        return predicate;
      })
      ..orderBy([(row) => OrderingTerm.asc(row.position)]);
    return query.get();
  }

  Future<void> clearAll() async {
    await delete(cacheEntries).go();
    await delete(projectRows).go();
    await delete(taskRows).go();
  }
}
