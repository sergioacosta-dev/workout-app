import 'package:drift/drift.dart';

class UserProfileTable extends Table {
  @override
  String get tableName => 'user_profile';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get goal => text()();
  TextColumn get why => text()();
  TextColumn get level => text()();
  TextColumn get equipment => text()();
  TextColumn get stylePref => text()();
  TextColumn get timePref => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
