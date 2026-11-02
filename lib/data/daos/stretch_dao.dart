import 'package:drift/drift.dart';
import '../database.dart';
import '../tables/stretch_sequences_table.dart';

part 'stretch_dao.g.dart';

@DriftAccessor(tables: [StretchSequencesTable, StretchSequenceItemsTable])
class StretchDao extends DatabaseAccessor<AppDatabase>
    with _$StretchDaoMixin {
  StretchDao(super.db);
}
