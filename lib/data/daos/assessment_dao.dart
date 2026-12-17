import 'package:drift/drift.dart';
import '../database.dart';
import '../tables/assessments_table.dart';

part 'assessment_dao.g.dart';

@DriftAccessor(tables: [AssessmentsTable])
class AssessmentDao extends DatabaseAccessor<AppDatabase>
    with _$AssessmentDaoMixin {
  AssessmentDao(super.db);

  Future<int> insertAttempt({
    required int level,
    required int rating,
    required bool settled,
    DateTime? completedAt,
  }) =>
      into(assessmentsTable).insert(AssessmentsTableCompanion.insert(
        level: level,
        rating: rating,
        settled: Value(settled),
        completedAt: Value(completedAt ?? DateTime.now()),
      ));

  /// The newest settled attempt (the user's starting level), or null.
  Future<AssessmentsTableData?> latestSettled() => (select(assessmentsTable)
        ..where((a) => a.settled.equals(true))
        ..orderBy([(a) => OrderingTerm.desc(a.id)])
        ..limit(1))
      .getSingleOrNull();

  /// Every settled attempt, oldest completion first.
  Future<List<AssessmentsTableData>> allSettled() => (select(assessmentsTable)
        ..where((a) => a.settled.equals(true))
        ..orderBy([(a) => OrderingTerm.asc(a.completedAt)]))
      .get();

  /// Attempts made after the latest settled one (all attempts when nothing
  /// has settled yet), oldest first: the ladder run in progress.
  Future<List<AssessmentsTableData>> currentRun() async {
    final settled = await latestSettled();
    final query = select(assessmentsTable)
      ..orderBy([(a) => OrderingTerm.asc(a.id)]);
    if (settled != null) {
      query.where((a) => a.id.isBiggerThanValue(settled.id));
    }
    return query.get();
  }
}
