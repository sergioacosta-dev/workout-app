import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/domain/owned_equipment.dart';
import 'package:workout_app/domain/weight_units.dart';
import 'package:workout_app/widgets/equipment_picker.dart';

import '../support/screen_harness.dart';

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  late OwnedEquipment latest;

  Future<void> pumpPicker(WidgetTester t, OwnedEquipment initial) async {
    latest = initial;
    final db = await seededDb(t);
    await pumpScreen(
      t,
      Scaffold(
        body: SingleChildScrollView(
          child: EquipmentPicker(
            initial: initial,
            onChanged: (next) => latest = next,
          ),
        ),
      ),
      db: db,
    );
  }

  Future<void> addWeight(WidgetTester t, String text) async {
    await t.tap(find.text('Add weight'));
    await settle(t);
    await t.enterText(find.byKey(const ValueKey('weight-field')), text);
    await t.tap(find.widgetWithText(FilledButton, 'Add'));
    await settle(t);
  }

  Future<void> tickDumbbells(WidgetTester t) async {
    await t.tap(find.widgetWithText(CheckboxListTile, 'Dumbbells'));
    await settle(t);
  }

  testWidgets('ticking Dumbbells offers to add weights', (t) async {
    await pumpPicker(t, const OwnedEquipment());
    expect(find.text('Add weight'), findsNothing);
    await tickDumbbells(t);
    expect(find.text('Add weight'), findsOneWidget);
    expect(latest.counts['Dumbbells'], 1);
  });

  testWidgets('owner inventory builds 10 lb pair, 25 lb and 35 lb singles',
      (t) async {
    await pumpPicker(t, const OwnedEquipment());
    await tickDumbbells(t);
    await addWeight(t, '10');
    await t.tap(find.byKey(const ValueKey('weight-inc-4.54')));
    await settle(t);
    await addWeight(t, '25');
    await addWeight(t, '35');
    expect(latest.dumbbellsKg, {4.54: 2, 11.34: 1, 15.88: 1});
    expect(latest.counts.containsKey('Dumbbells'), isFalse);
    expect(find.text('10 lb'), findsOneWidget);
    expect(find.text('35 lb'), findsOneWidget);
  });

  testWidgets('a weight can be deleted', (t) async {
    await pumpPicker(
      t,
      OwnedEquipment(dumbbellsKg: {4.54: 2, 11.34: 1}),
    );
    await t.tap(find.byKey(const ValueKey('weight-delete-11.34')));
    await settle(t);
    expect(latest.dumbbellsKg, {4.54: 2});
    expect(find.text('25 lb'), findsNothing);
  });

  for (final bad in ['0', 'abc', 'NaN', '-5', '', 'Infinity']) {
    testWidgets('rejects invalid weight "$bad"', (t) async {
      await pumpPicker(t, OwnedEquipment(dumbbellsKg: {4.54: 1}));
      await addWeight(t, bad);
      expect(latest.dumbbellsKg, {4.54: 1});
      expect(find.text('Enter a valid weight'), findsOneWidget);
    });
  }

  testWidgets('rejects a duplicate weight', (t) async {
    await pumpPicker(t, OwnedEquipment(dumbbellsKg: {4.54: 1}));
    await addWeight(t, '10');
    expect(latest.dumbbellsKg, {4.54: 1});
    expect(find.text('Already added'), findsOneWidget);
  });

  testWidgets('switching to kg relabels without changing stored kilograms',
      (t) async {
    await pumpPicker(t, OwnedEquipment(dumbbellsKg: {4.54: 1}));
    expect(find.text('10 lb'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('unit-kg')));
    await settle(t);
    expect(find.text('4.5 kg'), findsOneWidget);
    expect(latest.dumbbellsKg, {4.54: 1});
    expect(latest.unit, WeightUnit.kg);
  });

  testWidgets('legacy dumbbells open ticked and ask for weights', (t) async {
    await pumpPicker(t, OwnedEquipment.decode('{"Dumbbells":2}'));
    expect(
      t.widget<CheckboxListTile>(find.widgetWithText(CheckboxListTile, 'Dumbbells')).value,
      isTrue,
    );
    expect(find.text('Add your dumbbell weights'), findsOneWidget);
    expect(find.text('Add weight'), findsOneWidget);
  });

  testWidgets('other equipment is a plain tick with no quantity buttons',
      (t) async {
    await pumpPicker(t, const OwnedEquipment());
    final mat = find.widgetWithText(CheckboxListTile, 'Yoga Mat');
    await t.ensureVisible(mat);
    await settle(t);
    await t.tap(mat);
    await settle(t);
    expect(latest.counts['Yoga Mat'], 1);
    expect(find.byIcon(Icons.add_circle_outline), findsNothing);
  });

  testWidgets('groups are headed and Full gym ticks the gym', (t) async {
    await pumpPicker(t, const OwnedEquipment());
    for (final heading in [
      'Free weights',
      'Racks and benches',
      'Cables and machines',
      'Cardio',
      'Other gear',
    ]) {
      expect(find.text(heading), findsOneWidget, reason: heading);
    }
    expect(find.text('Add equipment'), findsNothing);
    await t.tap(find.text('Full gym'));
    await settle(t);
    expect(latest.counts['Treadmill'], 1);
    expect(latest.counts.containsKey('Chair'), isFalse);
    bool? ticked(String name) => t
        .widget<CheckboxListTile>(find.widgetWithText(CheckboxListTile, name))
        .value;
    expect(ticked('Treadmill'), isTrue);
    expect(ticked('Chair'), isFalse);
  });

  testWidgets('the unit toggle is available without Dumbbells ticked', (t) async {
    await pumpPicker(t, const OwnedEquipment());
    expect(find.byKey(const ValueKey('unit-kg')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('unit-kg')));
    await settle(t);
    expect(latest.unit, WeightUnit.kg);
  });

  testWidgets('unticking Dumbbells with weights asks first; cancel keeps them',
      (t) async {
    await pumpPicker(t, OwnedEquipment(dumbbellsKg: {4.54: 2, 11.34: 1}));
    await tickDumbbells(t);
    expect(find.text('Remove all dumbbell weights?'), findsOneWidget);
    await t.tap(find.text('Keep'));
    await settle(t);
    expect(latest.dumbbellsKg, {4.54: 2, 11.34: 1});
    expect(find.text('Add weight'), findsOneWidget);
  });

  testWidgets('confirming the untick clears the weights', (t) async {
    await pumpPicker(t, OwnedEquipment(dumbbellsKg: {4.54: 2, 11.34: 1}));
    await tickDumbbells(t);
    await t.tap(find.text('Remove'));
    await settle(t);
    expect(latest.dumbbellsKg, isEmpty);
    expect(latest.counts.containsKey('Dumbbells'), isFalse);
    expect(find.text('Add weight'), findsNothing);
  });

  testWidgets('unticking legacy dumbbells needs no confirmation', (t) async {
    await pumpPicker(t, OwnedEquipment.decode('{"Dumbbells":2}'));
    await tickDumbbells(t);
    expect(find.text('Remove all dumbbell weights?'), findsNothing);
    expect(latest.counts.containsKey('Dumbbells'), isFalse);
  });

  testWidgets('a weight within tolerance of an owned one is a duplicate',
      (t) async {
    await pumpPicker(
      t,
      OwnedEquipment(dumbbellsKg: {11.34: 1}, unit: WeightUnit.kg),
    );
    await addWeight(t, '11.5');
    expect(latest.dumbbellsKg, {11.34: 1});
    expect(find.text('Already added'), findsOneWidget);
  });

  testWidgets('a genuinely different weight is still accepted', (t) async {
    await pumpPicker(
      t,
      OwnedEquipment(dumbbellsKg: {11.34: 1}, unit: WeightUnit.kg),
    );
    await addWeight(t, '12.5');
    expect(latest.dumbbellsKg.keys, containsAll([11.34, 12.5]));
  });

  testWidgets('a huge weight is rejected', (t) async {
    await pumpPicker(t, OwnedEquipment(dumbbellsKg: {4.54: 1}));
    await addWeight(t, '9999');
    expect(latest.dumbbellsKg, {4.54: 1});
    expect(find.text('Enter a valid weight'), findsOneWidget);
  });
}
