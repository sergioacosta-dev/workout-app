import 'package:drift/drift.dart';

class ExercisesTable extends Table {
  @override
  String get tableName => 'exercises';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get muscleGroups => text()(); // comma-separated
  TextColumn get equipment => text()();
  TextColumn get style => text()(); // weightlifting, cardio, hiit, yoga, stretching
  TextColumn get instructions => text()();
  TextColumn get imagePath => text().nullable()();
  BoolColumn get isHold => boolean().withDefault(const Constant(false))();
  BoolColumn get isPreset => boolean().withDefault(const Constant(true))();
  TextColumn get role => text().withDefault(const Constant('strength'))();
  TextColumn get tier => text().withDefault(const Constant('beginner'))();
  TextColumn get progressesTo => text().nullable()(); // name of the harder variant
  IntColumn get requiredQty => integer().withDefault(const Constant(1))();
}
