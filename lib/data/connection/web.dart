import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';
import 'package:flutter/foundation.dart';

QueryExecutor openConnection() => LazyDatabase(() async {
  final result = await WasmDatabase.open(
    databaseName: 'workout',
    sqlite3Uri: Uri.parse('sqlite3.wasm'),
    driftWorkerUri: Uri.parse('drift_worker.js'),
  );
  debugPrint(
    'database: ${result.chosenImplementation} '
    'missing: ${result.missingFeatures}',
  );
  // Memory only would lose every workout on reload, so fail loudly instead.
  if (result.chosenImplementation == WasmStorageImplementation.inMemory) {
    throw StateError('This browser cannot save data.');
  }
  return result.resolvedExecutor;
});
