// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $UserProfileTableTable extends UserProfileTable
    with TableInfo<$UserProfileTableTable, UserProfileTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserProfileTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _goalMeta = const VerificationMeta('goal');
  @override
  late final GeneratedColumn<String> goal = GeneratedColumn<String>(
    'goal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _whyMeta = const VerificationMeta('why');
  @override
  late final GeneratedColumn<String> why = GeneratedColumn<String>(
    'why',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _equipmentMeta = const VerificationMeta(
    'equipment',
  );
  @override
  late final GeneratedColumn<String> equipment = GeneratedColumn<String>(
    'equipment',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stylePrefMeta = const VerificationMeta(
    'stylePref',
  );
  @override
  late final GeneratedColumn<String> stylePref = GeneratedColumn<String>(
    'style_pref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timePrefMeta = const VerificationMeta(
    'timePref',
  );
  @override
  late final GeneratedColumn<String> timePref = GeneratedColumn<String>(
    'time_pref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    goal,
    why,
    level,
    equipment,
    stylePref,
    timePref,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_profile';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserProfileTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('goal')) {
      context.handle(
        _goalMeta,
        goal.isAcceptableOrUnknown(data['goal']!, _goalMeta),
      );
    } else if (isInserting) {
      context.missing(_goalMeta);
    }
    if (data.containsKey('why')) {
      context.handle(
        _whyMeta,
        why.isAcceptableOrUnknown(data['why']!, _whyMeta),
      );
    } else if (isInserting) {
      context.missing(_whyMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('equipment')) {
      context.handle(
        _equipmentMeta,
        equipment.isAcceptableOrUnknown(data['equipment']!, _equipmentMeta),
      );
    } else if (isInserting) {
      context.missing(_equipmentMeta);
    }
    if (data.containsKey('style_pref')) {
      context.handle(
        _stylePrefMeta,
        stylePref.isAcceptableOrUnknown(data['style_pref']!, _stylePrefMeta),
      );
    } else if (isInserting) {
      context.missing(_stylePrefMeta);
    }
    if (data.containsKey('time_pref')) {
      context.handle(
        _timePrefMeta,
        timePref.isAcceptableOrUnknown(data['time_pref']!, _timePrefMeta),
      );
    } else if (isInserting) {
      context.missing(_timePrefMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserProfileTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProfileTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      goal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal'],
      )!,
      why: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}why'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      )!,
      equipment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}equipment'],
      )!,
      stylePref: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}style_pref'],
      )!,
      timePref: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_pref'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $UserProfileTableTable createAlias(String alias) {
    return $UserProfileTableTable(attachedDatabase, alias);
  }
}

class UserProfileTableData extends DataClass
    implements Insertable<UserProfileTableData> {
  final int id;
  final String goal;
  final String why;
  final String level;
  final String equipment;
  final String stylePref;
  final String timePref;
  final DateTime createdAt;
  const UserProfileTableData({
    required this.id,
    required this.goal,
    required this.why,
    required this.level,
    required this.equipment,
    required this.stylePref,
    required this.timePref,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['goal'] = Variable<String>(goal);
    map['why'] = Variable<String>(why);
    map['level'] = Variable<String>(level);
    map['equipment'] = Variable<String>(equipment);
    map['style_pref'] = Variable<String>(stylePref);
    map['time_pref'] = Variable<String>(timePref);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  UserProfileTableCompanion toCompanion(bool nullToAbsent) {
    return UserProfileTableCompanion(
      id: Value(id),
      goal: Value(goal),
      why: Value(why),
      level: Value(level),
      equipment: Value(equipment),
      stylePref: Value(stylePref),
      timePref: Value(timePref),
      createdAt: Value(createdAt),
    );
  }

  factory UserProfileTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProfileTableData(
      id: serializer.fromJson<int>(json['id']),
      goal: serializer.fromJson<String>(json['goal']),
      why: serializer.fromJson<String>(json['why']),
      level: serializer.fromJson<String>(json['level']),
      equipment: serializer.fromJson<String>(json['equipment']),
      stylePref: serializer.fromJson<String>(json['stylePref']),
      timePref: serializer.fromJson<String>(json['timePref']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'goal': serializer.toJson<String>(goal),
      'why': serializer.toJson<String>(why),
      'level': serializer.toJson<String>(level),
      'equipment': serializer.toJson<String>(equipment),
      'stylePref': serializer.toJson<String>(stylePref),
      'timePref': serializer.toJson<String>(timePref),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  UserProfileTableData copyWith({
    int? id,
    String? goal,
    String? why,
    String? level,
    String? equipment,
    String? stylePref,
    String? timePref,
    DateTime? createdAt,
  }) => UserProfileTableData(
    id: id ?? this.id,
    goal: goal ?? this.goal,
    why: why ?? this.why,
    level: level ?? this.level,
    equipment: equipment ?? this.equipment,
    stylePref: stylePref ?? this.stylePref,
    timePref: timePref ?? this.timePref,
    createdAt: createdAt ?? this.createdAt,
  );
  UserProfileTableData copyWithCompanion(UserProfileTableCompanion data) {
    return UserProfileTableData(
      id: data.id.present ? data.id.value : this.id,
      goal: data.goal.present ? data.goal.value : this.goal,
      why: data.why.present ? data.why.value : this.why,
      level: data.level.present ? data.level.value : this.level,
      equipment: data.equipment.present ? data.equipment.value : this.equipment,
      stylePref: data.stylePref.present ? data.stylePref.value : this.stylePref,
      timePref: data.timePref.present ? data.timePref.value : this.timePref,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProfileTableData(')
          ..write('id: $id, ')
          ..write('goal: $goal, ')
          ..write('why: $why, ')
          ..write('level: $level, ')
          ..write('equipment: $equipment, ')
          ..write('stylePref: $stylePref, ')
          ..write('timePref: $timePref, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    goal,
    why,
    level,
    equipment,
    stylePref,
    timePref,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProfileTableData &&
          other.id == this.id &&
          other.goal == this.goal &&
          other.why == this.why &&
          other.level == this.level &&
          other.equipment == this.equipment &&
          other.stylePref == this.stylePref &&
          other.timePref == this.timePref &&
          other.createdAt == this.createdAt);
}

class UserProfileTableCompanion extends UpdateCompanion<UserProfileTableData> {
  final Value<int> id;
  final Value<String> goal;
  final Value<String> why;
  final Value<String> level;
  final Value<String> equipment;
  final Value<String> stylePref;
  final Value<String> timePref;
  final Value<DateTime> createdAt;
  const UserProfileTableCompanion({
    this.id = const Value.absent(),
    this.goal = const Value.absent(),
    this.why = const Value.absent(),
    this.level = const Value.absent(),
    this.equipment = const Value.absent(),
    this.stylePref = const Value.absent(),
    this.timePref = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  UserProfileTableCompanion.insert({
    this.id = const Value.absent(),
    required String goal,
    required String why,
    required String level,
    required String equipment,
    required String stylePref,
    required String timePref,
    this.createdAt = const Value.absent(),
  }) : goal = Value(goal),
       why = Value(why),
       level = Value(level),
       equipment = Value(equipment),
       stylePref = Value(stylePref),
       timePref = Value(timePref);
  static Insertable<UserProfileTableData> custom({
    Expression<int>? id,
    Expression<String>? goal,
    Expression<String>? why,
    Expression<String>? level,
    Expression<String>? equipment,
    Expression<String>? stylePref,
    Expression<String>? timePref,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (goal != null) 'goal': goal,
      if (why != null) 'why': why,
      if (level != null) 'level': level,
      if (equipment != null) 'equipment': equipment,
      if (stylePref != null) 'style_pref': stylePref,
      if (timePref != null) 'time_pref': timePref,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  UserProfileTableCompanion copyWith({
    Value<int>? id,
    Value<String>? goal,
    Value<String>? why,
    Value<String>? level,
    Value<String>? equipment,
    Value<String>? stylePref,
    Value<String>? timePref,
    Value<DateTime>? createdAt,
  }) {
    return UserProfileTableCompanion(
      id: id ?? this.id,
      goal: goal ?? this.goal,
      why: why ?? this.why,
      level: level ?? this.level,
      equipment: equipment ?? this.equipment,
      stylePref: stylePref ?? this.stylePref,
      timePref: timePref ?? this.timePref,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (goal.present) {
      map['goal'] = Variable<String>(goal.value);
    }
    if (why.present) {
      map['why'] = Variable<String>(why.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (equipment.present) {
      map['equipment'] = Variable<String>(equipment.value);
    }
    if (stylePref.present) {
      map['style_pref'] = Variable<String>(stylePref.value);
    }
    if (timePref.present) {
      map['time_pref'] = Variable<String>(timePref.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserProfileTableCompanion(')
          ..write('id: $id, ')
          ..write('goal: $goal, ')
          ..write('why: $why, ')
          ..write('level: $level, ')
          ..write('equipment: $equipment, ')
          ..write('stylePref: $stylePref, ')
          ..write('timePref: $timePref, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ExercisesTableTable extends ExercisesTable
    with TableInfo<$ExercisesTableTable, ExercisesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExercisesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _muscleGroupsMeta = const VerificationMeta(
    'muscleGroups',
  );
  @override
  late final GeneratedColumn<String> muscleGroups = GeneratedColumn<String>(
    'muscle_groups',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _equipmentMeta = const VerificationMeta(
    'equipment',
  );
  @override
  late final GeneratedColumn<String> equipment = GeneratedColumn<String>(
    'equipment',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _styleMeta = const VerificationMeta('style');
  @override
  late final GeneratedColumn<String> style = GeneratedColumn<String>(
    'style',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _instructionsMeta = const VerificationMeta(
    'instructions',
  );
  @override
  late final GeneratedColumn<String> instructions = GeneratedColumn<String>(
    'instructions',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isHoldMeta = const VerificationMeta('isHold');
  @override
  late final GeneratedColumn<bool> isHold = GeneratedColumn<bool>(
    'is_hold',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_hold" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isPresetMeta = const VerificationMeta(
    'isPreset',
  );
  @override
  late final GeneratedColumn<bool> isPreset = GeneratedColumn<bool>(
    'is_preset',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_preset" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('strength'),
  );
  static const VerificationMeta _tierMeta = const VerificationMeta('tier');
  @override
  late final GeneratedColumn<String> tier = GeneratedColumn<String>(
    'tier',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('beginner'),
  );
  static const VerificationMeta _progressesToMeta = const VerificationMeta(
    'progressesTo',
  );
  @override
  late final GeneratedColumn<String> progressesTo = GeneratedColumn<String>(
    'progresses_to',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _requiredQtyMeta = const VerificationMeta(
    'requiredQty',
  );
  @override
  late final GeneratedColumn<int> requiredQty = GeneratedColumn<int>(
    'required_qty',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    muscleGroups,
    equipment,
    style,
    instructions,
    imagePath,
    isHold,
    isPreset,
    role,
    tier,
    progressesTo,
    requiredQty,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExercisesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('muscle_groups')) {
      context.handle(
        _muscleGroupsMeta,
        muscleGroups.isAcceptableOrUnknown(
          data['muscle_groups']!,
          _muscleGroupsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_muscleGroupsMeta);
    }
    if (data.containsKey('equipment')) {
      context.handle(
        _equipmentMeta,
        equipment.isAcceptableOrUnknown(data['equipment']!, _equipmentMeta),
      );
    } else if (isInserting) {
      context.missing(_equipmentMeta);
    }
    if (data.containsKey('style')) {
      context.handle(
        _styleMeta,
        style.isAcceptableOrUnknown(data['style']!, _styleMeta),
      );
    } else if (isInserting) {
      context.missing(_styleMeta);
    }
    if (data.containsKey('instructions')) {
      context.handle(
        _instructionsMeta,
        instructions.isAcceptableOrUnknown(
          data['instructions']!,
          _instructionsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_instructionsMeta);
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    }
    if (data.containsKey('is_hold')) {
      context.handle(
        _isHoldMeta,
        isHold.isAcceptableOrUnknown(data['is_hold']!, _isHoldMeta),
      );
    }
    if (data.containsKey('is_preset')) {
      context.handle(
        _isPresetMeta,
        isPreset.isAcceptableOrUnknown(data['is_preset']!, _isPresetMeta),
      );
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    }
    if (data.containsKey('tier')) {
      context.handle(
        _tierMeta,
        tier.isAcceptableOrUnknown(data['tier']!, _tierMeta),
      );
    }
    if (data.containsKey('progresses_to')) {
      context.handle(
        _progressesToMeta,
        progressesTo.isAcceptableOrUnknown(
          data['progresses_to']!,
          _progressesToMeta,
        ),
      );
    }
    if (data.containsKey('required_qty')) {
      context.handle(
        _requiredQtyMeta,
        requiredQty.isAcceptableOrUnknown(
          data['required_qty']!,
          _requiredQtyMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExercisesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExercisesTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      muscleGroups: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}muscle_groups'],
      )!,
      equipment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}equipment'],
      )!,
      style: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}style'],
      )!,
      instructions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}instructions'],
      )!,
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      ),
      isHold: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_hold'],
      )!,
      isPreset: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_preset'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      tier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tier'],
      )!,
      progressesTo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}progresses_to'],
      ),
      requiredQty: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}required_qty'],
      )!,
    );
  }

  @override
  $ExercisesTableTable createAlias(String alias) {
    return $ExercisesTableTable(attachedDatabase, alias);
  }
}

class ExercisesTableData extends DataClass
    implements Insertable<ExercisesTableData> {
  final int id;
  final String name;
  final String muscleGroups;
  final String equipment;
  final String style;
  final String instructions;
  final String? imagePath;
  final bool isHold;
  final bool isPreset;
  final String role;
  final String tier;
  final String? progressesTo;
  final int requiredQty;
  const ExercisesTableData({
    required this.id,
    required this.name,
    required this.muscleGroups,
    required this.equipment,
    required this.style,
    required this.instructions,
    this.imagePath,
    required this.isHold,
    required this.isPreset,
    required this.role,
    required this.tier,
    this.progressesTo,
    required this.requiredQty,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['muscle_groups'] = Variable<String>(muscleGroups);
    map['equipment'] = Variable<String>(equipment);
    map['style'] = Variable<String>(style);
    map['instructions'] = Variable<String>(instructions);
    if (!nullToAbsent || imagePath != null) {
      map['image_path'] = Variable<String>(imagePath);
    }
    map['is_hold'] = Variable<bool>(isHold);
    map['is_preset'] = Variable<bool>(isPreset);
    map['role'] = Variable<String>(role);
    map['tier'] = Variable<String>(tier);
    if (!nullToAbsent || progressesTo != null) {
      map['progresses_to'] = Variable<String>(progressesTo);
    }
    map['required_qty'] = Variable<int>(requiredQty);
    return map;
  }

  ExercisesTableCompanion toCompanion(bool nullToAbsent) {
    return ExercisesTableCompanion(
      id: Value(id),
      name: Value(name),
      muscleGroups: Value(muscleGroups),
      equipment: Value(equipment),
      style: Value(style),
      instructions: Value(instructions),
      imagePath: imagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(imagePath),
      isHold: Value(isHold),
      isPreset: Value(isPreset),
      role: Value(role),
      tier: Value(tier),
      progressesTo: progressesTo == null && nullToAbsent
          ? const Value.absent()
          : Value(progressesTo),
      requiredQty: Value(requiredQty),
    );
  }

  factory ExercisesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExercisesTableData(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      muscleGroups: serializer.fromJson<String>(json['muscleGroups']),
      equipment: serializer.fromJson<String>(json['equipment']),
      style: serializer.fromJson<String>(json['style']),
      instructions: serializer.fromJson<String>(json['instructions']),
      imagePath: serializer.fromJson<String?>(json['imagePath']),
      isHold: serializer.fromJson<bool>(json['isHold']),
      isPreset: serializer.fromJson<bool>(json['isPreset']),
      role: serializer.fromJson<String>(json['role']),
      tier: serializer.fromJson<String>(json['tier']),
      progressesTo: serializer.fromJson<String?>(json['progressesTo']),
      requiredQty: serializer.fromJson<int>(json['requiredQty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'muscleGroups': serializer.toJson<String>(muscleGroups),
      'equipment': serializer.toJson<String>(equipment),
      'style': serializer.toJson<String>(style),
      'instructions': serializer.toJson<String>(instructions),
      'imagePath': serializer.toJson<String?>(imagePath),
      'isHold': serializer.toJson<bool>(isHold),
      'isPreset': serializer.toJson<bool>(isPreset),
      'role': serializer.toJson<String>(role),
      'tier': serializer.toJson<String>(tier),
      'progressesTo': serializer.toJson<String?>(progressesTo),
      'requiredQty': serializer.toJson<int>(requiredQty),
    };
  }

  ExercisesTableData copyWith({
    int? id,
    String? name,
    String? muscleGroups,
    String? equipment,
    String? style,
    String? instructions,
    Value<String?> imagePath = const Value.absent(),
    bool? isHold,
    bool? isPreset,
    String? role,
    String? tier,
    Value<String?> progressesTo = const Value.absent(),
    int? requiredQty,
  }) => ExercisesTableData(
    id: id ?? this.id,
    name: name ?? this.name,
    muscleGroups: muscleGroups ?? this.muscleGroups,
    equipment: equipment ?? this.equipment,
    style: style ?? this.style,
    instructions: instructions ?? this.instructions,
    imagePath: imagePath.present ? imagePath.value : this.imagePath,
    isHold: isHold ?? this.isHold,
    isPreset: isPreset ?? this.isPreset,
    role: role ?? this.role,
    tier: tier ?? this.tier,
    progressesTo: progressesTo.present ? progressesTo.value : this.progressesTo,
    requiredQty: requiredQty ?? this.requiredQty,
  );
  ExercisesTableData copyWithCompanion(ExercisesTableCompanion data) {
    return ExercisesTableData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      muscleGroups: data.muscleGroups.present
          ? data.muscleGroups.value
          : this.muscleGroups,
      equipment: data.equipment.present ? data.equipment.value : this.equipment,
      style: data.style.present ? data.style.value : this.style,
      instructions: data.instructions.present
          ? data.instructions.value
          : this.instructions,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      isHold: data.isHold.present ? data.isHold.value : this.isHold,
      isPreset: data.isPreset.present ? data.isPreset.value : this.isPreset,
      role: data.role.present ? data.role.value : this.role,
      tier: data.tier.present ? data.tier.value : this.tier,
      progressesTo: data.progressesTo.present
          ? data.progressesTo.value
          : this.progressesTo,
      requiredQty: data.requiredQty.present
          ? data.requiredQty.value
          : this.requiredQty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExercisesTableData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('muscleGroups: $muscleGroups, ')
          ..write('equipment: $equipment, ')
          ..write('style: $style, ')
          ..write('instructions: $instructions, ')
          ..write('imagePath: $imagePath, ')
          ..write('isHold: $isHold, ')
          ..write('isPreset: $isPreset, ')
          ..write('role: $role, ')
          ..write('tier: $tier, ')
          ..write('progressesTo: $progressesTo, ')
          ..write('requiredQty: $requiredQty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    muscleGroups,
    equipment,
    style,
    instructions,
    imagePath,
    isHold,
    isPreset,
    role,
    tier,
    progressesTo,
    requiredQty,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExercisesTableData &&
          other.id == this.id &&
          other.name == this.name &&
          other.muscleGroups == this.muscleGroups &&
          other.equipment == this.equipment &&
          other.style == this.style &&
          other.instructions == this.instructions &&
          other.imagePath == this.imagePath &&
          other.isHold == this.isHold &&
          other.isPreset == this.isPreset &&
          other.role == this.role &&
          other.tier == this.tier &&
          other.progressesTo == this.progressesTo &&
          other.requiredQty == this.requiredQty);
}

class ExercisesTableCompanion extends UpdateCompanion<ExercisesTableData> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> muscleGroups;
  final Value<String> equipment;
  final Value<String> style;
  final Value<String> instructions;
  final Value<String?> imagePath;
  final Value<bool> isHold;
  final Value<bool> isPreset;
  final Value<String> role;
  final Value<String> tier;
  final Value<String?> progressesTo;
  final Value<int> requiredQty;
  const ExercisesTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.muscleGroups = const Value.absent(),
    this.equipment = const Value.absent(),
    this.style = const Value.absent(),
    this.instructions = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.isHold = const Value.absent(),
    this.isPreset = const Value.absent(),
    this.role = const Value.absent(),
    this.tier = const Value.absent(),
    this.progressesTo = const Value.absent(),
    this.requiredQty = const Value.absent(),
  });
  ExercisesTableCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String muscleGroups,
    required String equipment,
    required String style,
    required String instructions,
    this.imagePath = const Value.absent(),
    this.isHold = const Value.absent(),
    this.isPreset = const Value.absent(),
    this.role = const Value.absent(),
    this.tier = const Value.absent(),
    this.progressesTo = const Value.absent(),
    this.requiredQty = const Value.absent(),
  }) : name = Value(name),
       muscleGroups = Value(muscleGroups),
       equipment = Value(equipment),
       style = Value(style),
       instructions = Value(instructions);
  static Insertable<ExercisesTableData> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? muscleGroups,
    Expression<String>? equipment,
    Expression<String>? style,
    Expression<String>? instructions,
    Expression<String>? imagePath,
    Expression<bool>? isHold,
    Expression<bool>? isPreset,
    Expression<String>? role,
    Expression<String>? tier,
    Expression<String>? progressesTo,
    Expression<int>? requiredQty,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (muscleGroups != null) 'muscle_groups': muscleGroups,
      if (equipment != null) 'equipment': equipment,
      if (style != null) 'style': style,
      if (instructions != null) 'instructions': instructions,
      if (imagePath != null) 'image_path': imagePath,
      if (isHold != null) 'is_hold': isHold,
      if (isPreset != null) 'is_preset': isPreset,
      if (role != null) 'role': role,
      if (tier != null) 'tier': tier,
      if (progressesTo != null) 'progresses_to': progressesTo,
      if (requiredQty != null) 'required_qty': requiredQty,
    });
  }

  ExercisesTableCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? muscleGroups,
    Value<String>? equipment,
    Value<String>? style,
    Value<String>? instructions,
    Value<String?>? imagePath,
    Value<bool>? isHold,
    Value<bool>? isPreset,
    Value<String>? role,
    Value<String>? tier,
    Value<String?>? progressesTo,
    Value<int>? requiredQty,
  }) {
    return ExercisesTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      muscleGroups: muscleGroups ?? this.muscleGroups,
      equipment: equipment ?? this.equipment,
      style: style ?? this.style,
      instructions: instructions ?? this.instructions,
      imagePath: imagePath ?? this.imagePath,
      isHold: isHold ?? this.isHold,
      isPreset: isPreset ?? this.isPreset,
      role: role ?? this.role,
      tier: tier ?? this.tier,
      progressesTo: progressesTo ?? this.progressesTo,
      requiredQty: requiredQty ?? this.requiredQty,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (muscleGroups.present) {
      map['muscle_groups'] = Variable<String>(muscleGroups.value);
    }
    if (equipment.present) {
      map['equipment'] = Variable<String>(equipment.value);
    }
    if (style.present) {
      map['style'] = Variable<String>(style.value);
    }
    if (instructions.present) {
      map['instructions'] = Variable<String>(instructions.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (isHold.present) {
      map['is_hold'] = Variable<bool>(isHold.value);
    }
    if (isPreset.present) {
      map['is_preset'] = Variable<bool>(isPreset.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (tier.present) {
      map['tier'] = Variable<String>(tier.value);
    }
    if (progressesTo.present) {
      map['progresses_to'] = Variable<String>(progressesTo.value);
    }
    if (requiredQty.present) {
      map['required_qty'] = Variable<int>(requiredQty.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExercisesTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('muscleGroups: $muscleGroups, ')
          ..write('equipment: $equipment, ')
          ..write('style: $style, ')
          ..write('instructions: $instructions, ')
          ..write('imagePath: $imagePath, ')
          ..write('isHold: $isHold, ')
          ..write('isPreset: $isPreset, ')
          ..write('role: $role, ')
          ..write('tier: $tier, ')
          ..write('progressesTo: $progressesTo, ')
          ..write('requiredQty: $requiredQty')
          ..write(')'))
        .toString();
  }
}

class $EquipmentTableTable extends EquipmentTable
    with TableInfo<$EquipmentTableTable, EquipmentTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EquipmentTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isPresetMeta = const VerificationMeta(
    'isPreset',
  );
  @override
  late final GeneratedColumn<bool> isPreset = GeneratedColumn<bool>(
    'is_preset',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_preset" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, isPreset];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'equipment';
  @override
  VerificationContext validateIntegrity(
    Insertable<EquipmentTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('is_preset')) {
      context.handle(
        _isPresetMeta,
        isPreset.isAcceptableOrUnknown(data['is_preset']!, _isPresetMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EquipmentTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EquipmentTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      isPreset: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_preset'],
      )!,
    );
  }

  @override
  $EquipmentTableTable createAlias(String alias) {
    return $EquipmentTableTable(attachedDatabase, alias);
  }
}

class EquipmentTableData extends DataClass
    implements Insertable<EquipmentTableData> {
  final int id;
  final String name;
  final bool isPreset;
  const EquipmentTableData({
    required this.id,
    required this.name,
    required this.isPreset,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['is_preset'] = Variable<bool>(isPreset);
    return map;
  }

  EquipmentTableCompanion toCompanion(bool nullToAbsent) {
    return EquipmentTableCompanion(
      id: Value(id),
      name: Value(name),
      isPreset: Value(isPreset),
    );
  }

  factory EquipmentTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EquipmentTableData(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      isPreset: serializer.fromJson<bool>(json['isPreset']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'isPreset': serializer.toJson<bool>(isPreset),
    };
  }

  EquipmentTableData copyWith({int? id, String? name, bool? isPreset}) =>
      EquipmentTableData(
        id: id ?? this.id,
        name: name ?? this.name,
        isPreset: isPreset ?? this.isPreset,
      );
  EquipmentTableData copyWithCompanion(EquipmentTableCompanion data) {
    return EquipmentTableData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      isPreset: data.isPreset.present ? data.isPreset.value : this.isPreset,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EquipmentTableData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isPreset: $isPreset')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, isPreset);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EquipmentTableData &&
          other.id == this.id &&
          other.name == this.name &&
          other.isPreset == this.isPreset);
}

class EquipmentTableCompanion extends UpdateCompanion<EquipmentTableData> {
  final Value<int> id;
  final Value<String> name;
  final Value<bool> isPreset;
  const EquipmentTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.isPreset = const Value.absent(),
  });
  EquipmentTableCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.isPreset = const Value.absent(),
  }) : name = Value(name);
  static Insertable<EquipmentTableData> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<bool>? isPreset,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (isPreset != null) 'is_preset': isPreset,
    });
  }

  EquipmentTableCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<bool>? isPreset,
  }) {
    return EquipmentTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      isPreset: isPreset ?? this.isPreset,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (isPreset.present) {
      map['is_preset'] = Variable<bool>(isPreset.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EquipmentTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isPreset: $isPreset')
          ..write(')'))
        .toString();
  }
}

class $PlacesTableTable extends PlacesTable
    with TableInfo<$PlacesTableTable, PlacesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlacesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _equipmentMeta = const VerificationMeta(
    'equipment',
  );
  @override
  late final GeneratedColumn<String> equipment = GeneratedColumn<String>(
    'equipment',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastUsedMeta = const VerificationMeta(
    'lastUsed',
  );
  @override
  late final GeneratedColumn<int> lastUsed = GeneratedColumn<int>(
    'last_used',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, equipment, lastUsed];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'places';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlacesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('equipment')) {
      context.handle(
        _equipmentMeta,
        equipment.isAcceptableOrUnknown(data['equipment']!, _equipmentMeta),
      );
    } else if (isInserting) {
      context.missing(_equipmentMeta);
    }
    if (data.containsKey('last_used')) {
      context.handle(
        _lastUsedMeta,
        lastUsed.isAcceptableOrUnknown(data['last_used']!, _lastUsedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlacesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlacesTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      equipment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}equipment'],
      )!,
      lastUsed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_used'],
      )!,
    );
  }

  @override
  $PlacesTableTable createAlias(String alias) {
    return $PlacesTableTable(attachedDatabase, alias);
  }
}

class PlacesTableData extends DataClass implements Insertable<PlacesTableData> {
  final int id;
  final String name;
  final String equipment;

  /// Highest is the last used place. A counter, not a time: Drift stores
  /// times in whole seconds, which would tie.
  final int lastUsed;
  const PlacesTableData({
    required this.id,
    required this.name,
    required this.equipment,
    required this.lastUsed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['equipment'] = Variable<String>(equipment);
    map['last_used'] = Variable<int>(lastUsed);
    return map;
  }

  PlacesTableCompanion toCompanion(bool nullToAbsent) {
    return PlacesTableCompanion(
      id: Value(id),
      name: Value(name),
      equipment: Value(equipment),
      lastUsed: Value(lastUsed),
    );
  }

  factory PlacesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlacesTableData(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      equipment: serializer.fromJson<String>(json['equipment']),
      lastUsed: serializer.fromJson<int>(json['lastUsed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'equipment': serializer.toJson<String>(equipment),
      'lastUsed': serializer.toJson<int>(lastUsed),
    };
  }

  PlacesTableData copyWith({
    int? id,
    String? name,
    String? equipment,
    int? lastUsed,
  }) => PlacesTableData(
    id: id ?? this.id,
    name: name ?? this.name,
    equipment: equipment ?? this.equipment,
    lastUsed: lastUsed ?? this.lastUsed,
  );
  PlacesTableData copyWithCompanion(PlacesTableCompanion data) {
    return PlacesTableData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      equipment: data.equipment.present ? data.equipment.value : this.equipment,
      lastUsed: data.lastUsed.present ? data.lastUsed.value : this.lastUsed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlacesTableData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('equipment: $equipment, ')
          ..write('lastUsed: $lastUsed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, equipment, lastUsed);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlacesTableData &&
          other.id == this.id &&
          other.name == this.name &&
          other.equipment == this.equipment &&
          other.lastUsed == this.lastUsed);
}

class PlacesTableCompanion extends UpdateCompanion<PlacesTableData> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> equipment;
  final Value<int> lastUsed;
  const PlacesTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.equipment = const Value.absent(),
    this.lastUsed = const Value.absent(),
  });
  PlacesTableCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String equipment,
    this.lastUsed = const Value.absent(),
  }) : name = Value(name),
       equipment = Value(equipment);
  static Insertable<PlacesTableData> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? equipment,
    Expression<int>? lastUsed,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (equipment != null) 'equipment': equipment,
      if (lastUsed != null) 'last_used': lastUsed,
    });
  }

  PlacesTableCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? equipment,
    Value<int>? lastUsed,
  }) {
    return PlacesTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      equipment: equipment ?? this.equipment,
      lastUsed: lastUsed ?? this.lastUsed,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (equipment.present) {
      map['equipment'] = Variable<String>(equipment.value);
    }
    if (lastUsed.present) {
      map['last_used'] = Variable<int>(lastUsed.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlacesTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('equipment: $equipment, ')
          ..write('lastUsed: $lastUsed')
          ..write(')'))
        .toString();
  }
}

class $RoutinesTableTable extends RoutinesTable
    with TableInfo<$RoutinesTableTable, RoutinesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutinesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _styleMeta = const VerificationMeta('style');
  @override
  late final GeneratedColumn<String> style = GeneratedColumn<String>(
    'style',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _goalMeta = const VerificationMeta('goal');
  @override
  late final GeneratedColumn<String> goal = GeneratedColumn<String>(
    'goal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _equipmentMeta = const VerificationMeta(
    'equipment',
  );
  @override
  late final GeneratedColumn<String> equipment = GeneratedColumn<String>(
    'equipment',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _estimatedMinutesMeta = const VerificationMeta(
    'estimatedMinutes',
  );
  @override
  late final GeneratedColumn<int> estimatedMinutes = GeneratedColumn<int>(
    'estimated_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _placeIdMeta = const VerificationMeta(
    'placeId',
  );
  @override
  late final GeneratedColumn<int> placeId = GeneratedColumn<int>(
    'place_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES places (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _planRunIdMeta = const VerificationMeta(
    'planRunId',
  );
  @override
  late final GeneratedColumn<int> planRunId = GeneratedColumn<int>(
    'plan_run_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _planStepMeta = const VerificationMeta(
    'planStep',
  );
  @override
  late final GeneratedColumn<int> planStep = GeneratedColumn<int>(
    'plan_step',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    source,
    style,
    goal,
    level,
    equipment,
    estimatedMinutes,
    placeId,
    createdAt,
    planRunId,
    planStep,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routines';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoutinesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('style')) {
      context.handle(
        _styleMeta,
        style.isAcceptableOrUnknown(data['style']!, _styleMeta),
      );
    } else if (isInserting) {
      context.missing(_styleMeta);
    }
    if (data.containsKey('goal')) {
      context.handle(
        _goalMeta,
        goal.isAcceptableOrUnknown(data['goal']!, _goalMeta),
      );
    } else if (isInserting) {
      context.missing(_goalMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('equipment')) {
      context.handle(
        _equipmentMeta,
        equipment.isAcceptableOrUnknown(data['equipment']!, _equipmentMeta),
      );
    } else if (isInserting) {
      context.missing(_equipmentMeta);
    }
    if (data.containsKey('estimated_minutes')) {
      context.handle(
        _estimatedMinutesMeta,
        estimatedMinutes.isAcceptableOrUnknown(
          data['estimated_minutes']!,
          _estimatedMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_estimatedMinutesMeta);
    }
    if (data.containsKey('place_id')) {
      context.handle(
        _placeIdMeta,
        placeId.isAcceptableOrUnknown(data['place_id']!, _placeIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('plan_run_id')) {
      context.handle(
        _planRunIdMeta,
        planRunId.isAcceptableOrUnknown(data['plan_run_id']!, _planRunIdMeta),
      );
    }
    if (data.containsKey('plan_step')) {
      context.handle(
        _planStepMeta,
        planStep.isAcceptableOrUnknown(data['plan_step']!, _planStepMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RoutinesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutinesTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      style: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}style'],
      )!,
      goal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      )!,
      equipment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}equipment'],
      )!,
      estimatedMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}estimated_minutes'],
      )!,
      placeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}place_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      planRunId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plan_run_id'],
      ),
      planStep: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plan_step'],
      ),
    );
  }

  @override
  $RoutinesTableTable createAlias(String alias) {
    return $RoutinesTableTable(attachedDatabase, alias);
  }
}

class RoutinesTableData extends DataClass
    implements Insertable<RoutinesTableData> {
  final int id;
  final String name;
  final String description;
  final String source;
  final String style;
  final String goal;
  final String level;
  final String equipment;
  final int estimatedMinutes;
  final int? placeId;
  final DateTime createdAt;

  /// Set when this workout is a day of a plan.
  final int? planRunId;
  final int? planStep;
  const RoutinesTableData({
    required this.id,
    required this.name,
    required this.description,
    required this.source,
    required this.style,
    required this.goal,
    required this.level,
    required this.equipment,
    required this.estimatedMinutes,
    this.placeId,
    required this.createdAt,
    this.planRunId,
    this.planStep,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['source'] = Variable<String>(source);
    map['style'] = Variable<String>(style);
    map['goal'] = Variable<String>(goal);
    map['level'] = Variable<String>(level);
    map['equipment'] = Variable<String>(equipment);
    map['estimated_minutes'] = Variable<int>(estimatedMinutes);
    if (!nullToAbsent || placeId != null) {
      map['place_id'] = Variable<int>(placeId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || planRunId != null) {
      map['plan_run_id'] = Variable<int>(planRunId);
    }
    if (!nullToAbsent || planStep != null) {
      map['plan_step'] = Variable<int>(planStep);
    }
    return map;
  }

  RoutinesTableCompanion toCompanion(bool nullToAbsent) {
    return RoutinesTableCompanion(
      id: Value(id),
      name: Value(name),
      description: Value(description),
      source: Value(source),
      style: Value(style),
      goal: Value(goal),
      level: Value(level),
      equipment: Value(equipment),
      estimatedMinutes: Value(estimatedMinutes),
      placeId: placeId == null && nullToAbsent
          ? const Value.absent()
          : Value(placeId),
      createdAt: Value(createdAt),
      planRunId: planRunId == null && nullToAbsent
          ? const Value.absent()
          : Value(planRunId),
      planStep: planStep == null && nullToAbsent
          ? const Value.absent()
          : Value(planStep),
    );
  }

  factory RoutinesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoutinesTableData(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      source: serializer.fromJson<String>(json['source']),
      style: serializer.fromJson<String>(json['style']),
      goal: serializer.fromJson<String>(json['goal']),
      level: serializer.fromJson<String>(json['level']),
      equipment: serializer.fromJson<String>(json['equipment']),
      estimatedMinutes: serializer.fromJson<int>(json['estimatedMinutes']),
      placeId: serializer.fromJson<int?>(json['placeId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      planRunId: serializer.fromJson<int?>(json['planRunId']),
      planStep: serializer.fromJson<int?>(json['planStep']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'source': serializer.toJson<String>(source),
      'style': serializer.toJson<String>(style),
      'goal': serializer.toJson<String>(goal),
      'level': serializer.toJson<String>(level),
      'equipment': serializer.toJson<String>(equipment),
      'estimatedMinutes': serializer.toJson<int>(estimatedMinutes),
      'placeId': serializer.toJson<int?>(placeId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'planRunId': serializer.toJson<int?>(planRunId),
      'planStep': serializer.toJson<int?>(planStep),
    };
  }

  RoutinesTableData copyWith({
    int? id,
    String? name,
    String? description,
    String? source,
    String? style,
    String? goal,
    String? level,
    String? equipment,
    int? estimatedMinutes,
    Value<int?> placeId = const Value.absent(),
    DateTime? createdAt,
    Value<int?> planRunId = const Value.absent(),
    Value<int?> planStep = const Value.absent(),
  }) => RoutinesTableData(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    source: source ?? this.source,
    style: style ?? this.style,
    goal: goal ?? this.goal,
    level: level ?? this.level,
    equipment: equipment ?? this.equipment,
    estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
    placeId: placeId.present ? placeId.value : this.placeId,
    createdAt: createdAt ?? this.createdAt,
    planRunId: planRunId.present ? planRunId.value : this.planRunId,
    planStep: planStep.present ? planStep.value : this.planStep,
  );
  RoutinesTableData copyWithCompanion(RoutinesTableCompanion data) {
    return RoutinesTableData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      source: data.source.present ? data.source.value : this.source,
      style: data.style.present ? data.style.value : this.style,
      goal: data.goal.present ? data.goal.value : this.goal,
      level: data.level.present ? data.level.value : this.level,
      equipment: data.equipment.present ? data.equipment.value : this.equipment,
      estimatedMinutes: data.estimatedMinutes.present
          ? data.estimatedMinutes.value
          : this.estimatedMinutes,
      placeId: data.placeId.present ? data.placeId.value : this.placeId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      planRunId: data.planRunId.present ? data.planRunId.value : this.planRunId,
      planStep: data.planStep.present ? data.planStep.value : this.planStep,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoutinesTableData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('source: $source, ')
          ..write('style: $style, ')
          ..write('goal: $goal, ')
          ..write('level: $level, ')
          ..write('equipment: $equipment, ')
          ..write('estimatedMinutes: $estimatedMinutes, ')
          ..write('placeId: $placeId, ')
          ..write('createdAt: $createdAt, ')
          ..write('planRunId: $planRunId, ')
          ..write('planStep: $planStep')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    description,
    source,
    style,
    goal,
    level,
    equipment,
    estimatedMinutes,
    placeId,
    createdAt,
    planRunId,
    planStep,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoutinesTableData &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.source == this.source &&
          other.style == this.style &&
          other.goal == this.goal &&
          other.level == this.level &&
          other.equipment == this.equipment &&
          other.estimatedMinutes == this.estimatedMinutes &&
          other.placeId == this.placeId &&
          other.createdAt == this.createdAt &&
          other.planRunId == this.planRunId &&
          other.planStep == this.planStep);
}

class RoutinesTableCompanion extends UpdateCompanion<RoutinesTableData> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> description;
  final Value<String> source;
  final Value<String> style;
  final Value<String> goal;
  final Value<String> level;
  final Value<String> equipment;
  final Value<int> estimatedMinutes;
  final Value<int?> placeId;
  final Value<DateTime> createdAt;
  final Value<int?> planRunId;
  final Value<int?> planStep;
  const RoutinesTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.source = const Value.absent(),
    this.style = const Value.absent(),
    this.goal = const Value.absent(),
    this.level = const Value.absent(),
    this.equipment = const Value.absent(),
    this.estimatedMinutes = const Value.absent(),
    this.placeId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.planRunId = const Value.absent(),
    this.planStep = const Value.absent(),
  });
  RoutinesTableCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String description,
    required String source,
    required String style,
    required String goal,
    required String level,
    required String equipment,
    required int estimatedMinutes,
    this.placeId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.planRunId = const Value.absent(),
    this.planStep = const Value.absent(),
  }) : name = Value(name),
       description = Value(description),
       source = Value(source),
       style = Value(style),
       goal = Value(goal),
       level = Value(level),
       equipment = Value(equipment),
       estimatedMinutes = Value(estimatedMinutes);
  static Insertable<RoutinesTableData> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? source,
    Expression<String>? style,
    Expression<String>? goal,
    Expression<String>? level,
    Expression<String>? equipment,
    Expression<int>? estimatedMinutes,
    Expression<int>? placeId,
    Expression<DateTime>? createdAt,
    Expression<int>? planRunId,
    Expression<int>? planStep,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (source != null) 'source': source,
      if (style != null) 'style': style,
      if (goal != null) 'goal': goal,
      if (level != null) 'level': level,
      if (equipment != null) 'equipment': equipment,
      if (estimatedMinutes != null) 'estimated_minutes': estimatedMinutes,
      if (placeId != null) 'place_id': placeId,
      if (createdAt != null) 'created_at': createdAt,
      if (planRunId != null) 'plan_run_id': planRunId,
      if (planStep != null) 'plan_step': planStep,
    });
  }

  RoutinesTableCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? description,
    Value<String>? source,
    Value<String>? style,
    Value<String>? goal,
    Value<String>? level,
    Value<String>? equipment,
    Value<int>? estimatedMinutes,
    Value<int?>? placeId,
    Value<DateTime>? createdAt,
    Value<int?>? planRunId,
    Value<int?>? planStep,
  }) {
    return RoutinesTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      source: source ?? this.source,
      style: style ?? this.style,
      goal: goal ?? this.goal,
      level: level ?? this.level,
      equipment: equipment ?? this.equipment,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      placeId: placeId ?? this.placeId,
      createdAt: createdAt ?? this.createdAt,
      planRunId: planRunId ?? this.planRunId,
      planStep: planStep ?? this.planStep,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (style.present) {
      map['style'] = Variable<String>(style.value);
    }
    if (goal.present) {
      map['goal'] = Variable<String>(goal.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (equipment.present) {
      map['equipment'] = Variable<String>(equipment.value);
    }
    if (estimatedMinutes.present) {
      map['estimated_minutes'] = Variable<int>(estimatedMinutes.value);
    }
    if (placeId.present) {
      map['place_id'] = Variable<int>(placeId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (planRunId.present) {
      map['plan_run_id'] = Variable<int>(planRunId.value);
    }
    if (planStep.present) {
      map['plan_step'] = Variable<int>(planStep.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutinesTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('source: $source, ')
          ..write('style: $style, ')
          ..write('goal: $goal, ')
          ..write('level: $level, ')
          ..write('equipment: $equipment, ')
          ..write('estimatedMinutes: $estimatedMinutes, ')
          ..write('placeId: $placeId, ')
          ..write('createdAt: $createdAt, ')
          ..write('planRunId: $planRunId, ')
          ..write('planStep: $planStep')
          ..write(')'))
        .toString();
  }
}

class $RoutineExercisesTableTable extends RoutineExercisesTable
    with TableInfo<$RoutineExercisesTableTable, RoutineExercisesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutineExercisesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<int> routineId = GeneratedColumn<int>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES routines (id)',
    ),
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<int> exerciseId = GeneratedColumn<int>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exercises (id)',
    ),
  );
  static const VerificationMeta _setsMeta = const VerificationMeta('sets');
  @override
  late final GeneratedColumn<int> sets = GeneratedColumn<int>(
    'sets',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationSecMeta = const VerificationMeta(
    'durationSec',
  );
  @override
  late final GeneratedColumn<int> durationSec = GeneratedColumn<int>(
    'duration_sec',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _restSecMeta = const VerificationMeta(
    'restSec',
  );
  @override
  late final GeneratedColumn<int> restSec = GeneratedColumn<int>(
    'rest_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(60),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    routineId,
    exerciseId,
    sets,
    reps,
    durationSec,
    restSec,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routine_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoutineExercisesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('sets')) {
      context.handle(
        _setsMeta,
        sets.isAcceptableOrUnknown(data['sets']!, _setsMeta),
      );
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('duration_sec')) {
      context.handle(
        _durationSecMeta,
        durationSec.isAcceptableOrUnknown(
          data['duration_sec']!,
          _durationSecMeta,
        ),
      );
    }
    if (data.containsKey('rest_sec')) {
      context.handle(
        _restSecMeta,
        restSec.isAcceptableOrUnknown(data['rest_sec']!, _restSecMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RoutineExercisesTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutineExercisesTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}routine_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exercise_id'],
      )!,
      sets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sets'],
      )!,
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      ),
      durationSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_sec'],
      ),
      restSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_sec'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $RoutineExercisesTableTable createAlias(String alias) {
    return $RoutineExercisesTableTable(attachedDatabase, alias);
  }
}

class RoutineExercisesTableData extends DataClass
    implements Insertable<RoutineExercisesTableData> {
  final int id;
  final int routineId;
  final int exerciseId;
  final int sets;
  final int? reps;
  final int? durationSec;
  final int restSec;
  final int sortOrder;
  const RoutineExercisesTableData({
    required this.id,
    required this.routineId,
    required this.exerciseId,
    required this.sets,
    this.reps,
    this.durationSec,
    required this.restSec,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['routine_id'] = Variable<int>(routineId);
    map['exercise_id'] = Variable<int>(exerciseId);
    map['sets'] = Variable<int>(sets);
    if (!nullToAbsent || reps != null) {
      map['reps'] = Variable<int>(reps);
    }
    if (!nullToAbsent || durationSec != null) {
      map['duration_sec'] = Variable<int>(durationSec);
    }
    map['rest_sec'] = Variable<int>(restSec);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  RoutineExercisesTableCompanion toCompanion(bool nullToAbsent) {
    return RoutineExercisesTableCompanion(
      id: Value(id),
      routineId: Value(routineId),
      exerciseId: Value(exerciseId),
      sets: Value(sets),
      reps: reps == null && nullToAbsent ? const Value.absent() : Value(reps),
      durationSec: durationSec == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSec),
      restSec: Value(restSec),
      sortOrder: Value(sortOrder),
    );
  }

  factory RoutineExercisesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoutineExercisesTableData(
      id: serializer.fromJson<int>(json['id']),
      routineId: serializer.fromJson<int>(json['routineId']),
      exerciseId: serializer.fromJson<int>(json['exerciseId']),
      sets: serializer.fromJson<int>(json['sets']),
      reps: serializer.fromJson<int?>(json['reps']),
      durationSec: serializer.fromJson<int?>(json['durationSec']),
      restSec: serializer.fromJson<int>(json['restSec']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'routineId': serializer.toJson<int>(routineId),
      'exerciseId': serializer.toJson<int>(exerciseId),
      'sets': serializer.toJson<int>(sets),
      'reps': serializer.toJson<int?>(reps),
      'durationSec': serializer.toJson<int?>(durationSec),
      'restSec': serializer.toJson<int>(restSec),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  RoutineExercisesTableData copyWith({
    int? id,
    int? routineId,
    int? exerciseId,
    int? sets,
    Value<int?> reps = const Value.absent(),
    Value<int?> durationSec = const Value.absent(),
    int? restSec,
    int? sortOrder,
  }) => RoutineExercisesTableData(
    id: id ?? this.id,
    routineId: routineId ?? this.routineId,
    exerciseId: exerciseId ?? this.exerciseId,
    sets: sets ?? this.sets,
    reps: reps.present ? reps.value : this.reps,
    durationSec: durationSec.present ? durationSec.value : this.durationSec,
    restSec: restSec ?? this.restSec,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  RoutineExercisesTableData copyWithCompanion(
    RoutineExercisesTableCompanion data,
  ) {
    return RoutineExercisesTableData(
      id: data.id.present ? data.id.value : this.id,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      sets: data.sets.present ? data.sets.value : this.sets,
      reps: data.reps.present ? data.reps.value : this.reps,
      durationSec: data.durationSec.present
          ? data.durationSec.value
          : this.durationSec,
      restSec: data.restSec.present ? data.restSec.value : this.restSec,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoutineExercisesTableData(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('sets: $sets, ')
          ..write('reps: $reps, ')
          ..write('durationSec: $durationSec, ')
          ..write('restSec: $restSec, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    routineId,
    exerciseId,
    sets,
    reps,
    durationSec,
    restSec,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoutineExercisesTableData &&
          other.id == this.id &&
          other.routineId == this.routineId &&
          other.exerciseId == this.exerciseId &&
          other.sets == this.sets &&
          other.reps == this.reps &&
          other.durationSec == this.durationSec &&
          other.restSec == this.restSec &&
          other.sortOrder == this.sortOrder);
}

class RoutineExercisesTableCompanion
    extends UpdateCompanion<RoutineExercisesTableData> {
  final Value<int> id;
  final Value<int> routineId;
  final Value<int> exerciseId;
  final Value<int> sets;
  final Value<int?> reps;
  final Value<int?> durationSec;
  final Value<int> restSec;
  final Value<int> sortOrder;
  const RoutineExercisesTableCompanion({
    this.id = const Value.absent(),
    this.routineId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.sets = const Value.absent(),
    this.reps = const Value.absent(),
    this.durationSec = const Value.absent(),
    this.restSec = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  RoutineExercisesTableCompanion.insert({
    this.id = const Value.absent(),
    required int routineId,
    required int exerciseId,
    this.sets = const Value.absent(),
    this.reps = const Value.absent(),
    this.durationSec = const Value.absent(),
    this.restSec = const Value.absent(),
    required int sortOrder,
  }) : routineId = Value(routineId),
       exerciseId = Value(exerciseId),
       sortOrder = Value(sortOrder);
  static Insertable<RoutineExercisesTableData> custom({
    Expression<int>? id,
    Expression<int>? routineId,
    Expression<int>? exerciseId,
    Expression<int>? sets,
    Expression<int>? reps,
    Expression<int>? durationSec,
    Expression<int>? restSec,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (routineId != null) 'routine_id': routineId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (sets != null) 'sets': sets,
      if (reps != null) 'reps': reps,
      if (durationSec != null) 'duration_sec': durationSec,
      if (restSec != null) 'rest_sec': restSec,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  RoutineExercisesTableCompanion copyWith({
    Value<int>? id,
    Value<int>? routineId,
    Value<int>? exerciseId,
    Value<int>? sets,
    Value<int?>? reps,
    Value<int?>? durationSec,
    Value<int>? restSec,
    Value<int>? sortOrder,
  }) {
    return RoutineExercisesTableCompanion(
      id: id ?? this.id,
      routineId: routineId ?? this.routineId,
      exerciseId: exerciseId ?? this.exerciseId,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      durationSec: durationSec ?? this.durationSec,
      restSec: restSec ?? this.restSec,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<int>(routineId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<int>(exerciseId.value);
    }
    if (sets.present) {
      map['sets'] = Variable<int>(sets.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (durationSec.present) {
      map['duration_sec'] = Variable<int>(durationSec.value);
    }
    if (restSec.present) {
      map['rest_sec'] = Variable<int>(restSec.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutineExercisesTableCompanion(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('sets: $sets, ')
          ..write('reps: $reps, ')
          ..write('durationSec: $durationSec, ')
          ..write('restSec: $restSec, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $WorkoutSessionsTableTable extends WorkoutSessionsTable
    with TableInfo<$WorkoutSessionsTableTable, WorkoutSessionsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutSessionsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<int> routineId = GeneratedColumn<int>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES routines (id)',
    ),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, routineId, startedAt, completedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutSessionsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutSessionsTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutSessionsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}routine_id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
    );
  }

  @override
  $WorkoutSessionsTableTable createAlias(String alias) {
    return $WorkoutSessionsTableTable(attachedDatabase, alias);
  }
}

class WorkoutSessionsTableData extends DataClass
    implements Insertable<WorkoutSessionsTableData> {
  final int id;
  final int routineId;
  final DateTime startedAt;
  final DateTime? completedAt;
  const WorkoutSessionsTableData({
    required this.id,
    required this.routineId,
    required this.startedAt,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['routine_id'] = Variable<int>(routineId);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    return map;
  }

  WorkoutSessionsTableCompanion toCompanion(bool nullToAbsent) {
    return WorkoutSessionsTableCompanion(
      id: Value(id),
      routineId: Value(routineId),
      startedAt: Value(startedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory WorkoutSessionsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutSessionsTableData(
      id: serializer.fromJson<int>(json['id']),
      routineId: serializer.fromJson<int>(json['routineId']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'routineId': serializer.toJson<int>(routineId),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
    };
  }

  WorkoutSessionsTableData copyWith({
    int? id,
    int? routineId,
    DateTime? startedAt,
    Value<DateTime?> completedAt = const Value.absent(),
  }) => WorkoutSessionsTableData(
    id: id ?? this.id,
    routineId: routineId ?? this.routineId,
    startedAt: startedAt ?? this.startedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  WorkoutSessionsTableData copyWithCompanion(
    WorkoutSessionsTableCompanion data,
  ) {
    return WorkoutSessionsTableData(
      id: data.id.present ? data.id.value : this.id,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSessionsTableData(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, routineId, startedAt, completedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutSessionsTableData &&
          other.id == this.id &&
          other.routineId == this.routineId &&
          other.startedAt == this.startedAt &&
          other.completedAt == this.completedAt);
}

class WorkoutSessionsTableCompanion
    extends UpdateCompanion<WorkoutSessionsTableData> {
  final Value<int> id;
  final Value<int> routineId;
  final Value<DateTime> startedAt;
  final Value<DateTime?> completedAt;
  const WorkoutSessionsTableCompanion({
    this.id = const Value.absent(),
    this.routineId = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
  });
  WorkoutSessionsTableCompanion.insert({
    this.id = const Value.absent(),
    required int routineId,
    required DateTime startedAt,
    this.completedAt = const Value.absent(),
  }) : routineId = Value(routineId),
       startedAt = Value(startedAt);
  static Insertable<WorkoutSessionsTableData> custom({
    Expression<int>? id,
    Expression<int>? routineId,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? completedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (routineId != null) 'routine_id': routineId,
      if (startedAt != null) 'started_at': startedAt,
      if (completedAt != null) 'completed_at': completedAt,
    });
  }

  WorkoutSessionsTableCompanion copyWith({
    Value<int>? id,
    Value<int>? routineId,
    Value<DateTime>? startedAt,
    Value<DateTime?>? completedAt,
  }) {
    return WorkoutSessionsTableCompanion(
      id: id ?? this.id,
      routineId: routineId ?? this.routineId,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<int>(routineId.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSessionsTableCompanion(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }
}

class $SessionSetsTableTable extends SessionSetsTable
    with TableInfo<$SessionSetsTableTable, SessionSetsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionSetsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_sessions (id)',
    ),
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<int> exerciseId = GeneratedColumn<int>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exercises (id)',
    ),
  );
  static const VerificationMeta _setNumberMeta = const VerificationMeta(
    'setNumber',
  );
  @override
  late final GeneratedColumn<int> setNumber = GeneratedColumn<int>(
    'set_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _holdSecMeta = const VerificationMeta(
    'holdSec',
  );
  @override
  late final GeneratedColumn<int> holdSec = GeneratedColumn<int>(
    'hold_sec',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedMeta = const VerificationMeta(
    'completed',
  );
  @override
  late final GeneratedColumn<bool> completed = GeneratedColumn<bool>(
    'completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    exerciseId,
    setNumber,
    reps,
    weightKg,
    holdSec,
    completed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_sets';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionSetsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('set_number')) {
      context.handle(
        _setNumberMeta,
        setNumber.isAcceptableOrUnknown(data['set_number']!, _setNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_setNumberMeta);
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    }
    if (data.containsKey('hold_sec')) {
      context.handle(
        _holdSecMeta,
        holdSec.isAcceptableOrUnknown(data['hold_sec']!, _holdSecMeta),
      );
    }
    if (data.containsKey('completed')) {
      context.handle(
        _completedMeta,
        completed.isAcceptableOrUnknown(data['completed']!, _completedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SessionSetsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionSetsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exercise_id'],
      )!,
      setNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}set_number'],
      )!,
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      ),
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      ),
      holdSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hold_sec'],
      ),
      completed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}completed'],
      )!,
    );
  }

  @override
  $SessionSetsTableTable createAlias(String alias) {
    return $SessionSetsTableTable(attachedDatabase, alias);
  }
}

class SessionSetsTableData extends DataClass
    implements Insertable<SessionSetsTableData> {
  final int id;
  final int sessionId;
  final int exerciseId;
  final int setNumber;
  final int? reps;
  final double? weightKg;
  final int? holdSec;
  final bool completed;
  const SessionSetsTableData({
    required this.id,
    required this.sessionId,
    required this.exerciseId,
    required this.setNumber,
    this.reps,
    this.weightKg,
    this.holdSec,
    required this.completed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<int>(sessionId);
    map['exercise_id'] = Variable<int>(exerciseId);
    map['set_number'] = Variable<int>(setNumber);
    if (!nullToAbsent || reps != null) {
      map['reps'] = Variable<int>(reps);
    }
    if (!nullToAbsent || weightKg != null) {
      map['weight_kg'] = Variable<double>(weightKg);
    }
    if (!nullToAbsent || holdSec != null) {
      map['hold_sec'] = Variable<int>(holdSec);
    }
    map['completed'] = Variable<bool>(completed);
    return map;
  }

  SessionSetsTableCompanion toCompanion(bool nullToAbsent) {
    return SessionSetsTableCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      exerciseId: Value(exerciseId),
      setNumber: Value(setNumber),
      reps: reps == null && nullToAbsent ? const Value.absent() : Value(reps),
      weightKg: weightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(weightKg),
      holdSec: holdSec == null && nullToAbsent
          ? const Value.absent()
          : Value(holdSec),
      completed: Value(completed),
    );
  }

  factory SessionSetsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionSetsTableData(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<int>(json['sessionId']),
      exerciseId: serializer.fromJson<int>(json['exerciseId']),
      setNumber: serializer.fromJson<int>(json['setNumber']),
      reps: serializer.fromJson<int?>(json['reps']),
      weightKg: serializer.fromJson<double?>(json['weightKg']),
      holdSec: serializer.fromJson<int?>(json['holdSec']),
      completed: serializer.fromJson<bool>(json['completed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<int>(sessionId),
      'exerciseId': serializer.toJson<int>(exerciseId),
      'setNumber': serializer.toJson<int>(setNumber),
      'reps': serializer.toJson<int?>(reps),
      'weightKg': serializer.toJson<double?>(weightKg),
      'holdSec': serializer.toJson<int?>(holdSec),
      'completed': serializer.toJson<bool>(completed),
    };
  }

  SessionSetsTableData copyWith({
    int? id,
    int? sessionId,
    int? exerciseId,
    int? setNumber,
    Value<int?> reps = const Value.absent(),
    Value<double?> weightKg = const Value.absent(),
    Value<int?> holdSec = const Value.absent(),
    bool? completed,
  }) => SessionSetsTableData(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    exerciseId: exerciseId ?? this.exerciseId,
    setNumber: setNumber ?? this.setNumber,
    reps: reps.present ? reps.value : this.reps,
    weightKg: weightKg.present ? weightKg.value : this.weightKg,
    holdSec: holdSec.present ? holdSec.value : this.holdSec,
    completed: completed ?? this.completed,
  );
  SessionSetsTableData copyWithCompanion(SessionSetsTableCompanion data) {
    return SessionSetsTableData(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      setNumber: data.setNumber.present ? data.setNumber.value : this.setNumber,
      reps: data.reps.present ? data.reps.value : this.reps,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      holdSec: data.holdSec.present ? data.holdSec.value : this.holdSec,
      completed: data.completed.present ? data.completed.value : this.completed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionSetsTableData(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('setNumber: $setNumber, ')
          ..write('reps: $reps, ')
          ..write('weightKg: $weightKg, ')
          ..write('holdSec: $holdSec, ')
          ..write('completed: $completed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    exerciseId,
    setNumber,
    reps,
    weightKg,
    holdSec,
    completed,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionSetsTableData &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.exerciseId == this.exerciseId &&
          other.setNumber == this.setNumber &&
          other.reps == this.reps &&
          other.weightKg == this.weightKg &&
          other.holdSec == this.holdSec &&
          other.completed == this.completed);
}

class SessionSetsTableCompanion extends UpdateCompanion<SessionSetsTableData> {
  final Value<int> id;
  final Value<int> sessionId;
  final Value<int> exerciseId;
  final Value<int> setNumber;
  final Value<int?> reps;
  final Value<double?> weightKg;
  final Value<int?> holdSec;
  final Value<bool> completed;
  const SessionSetsTableCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.setNumber = const Value.absent(),
    this.reps = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.holdSec = const Value.absent(),
    this.completed = const Value.absent(),
  });
  SessionSetsTableCompanion.insert({
    this.id = const Value.absent(),
    required int sessionId,
    required int exerciseId,
    required int setNumber,
    this.reps = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.holdSec = const Value.absent(),
    this.completed = const Value.absent(),
  }) : sessionId = Value(sessionId),
       exerciseId = Value(exerciseId),
       setNumber = Value(setNumber);
  static Insertable<SessionSetsTableData> custom({
    Expression<int>? id,
    Expression<int>? sessionId,
    Expression<int>? exerciseId,
    Expression<int>? setNumber,
    Expression<int>? reps,
    Expression<double>? weightKg,
    Expression<int>? holdSec,
    Expression<bool>? completed,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (setNumber != null) 'set_number': setNumber,
      if (reps != null) 'reps': reps,
      if (weightKg != null) 'weight_kg': weightKg,
      if (holdSec != null) 'hold_sec': holdSec,
      if (completed != null) 'completed': completed,
    });
  }

  SessionSetsTableCompanion copyWith({
    Value<int>? id,
    Value<int>? sessionId,
    Value<int>? exerciseId,
    Value<int>? setNumber,
    Value<int?>? reps,
    Value<double?>? weightKg,
    Value<int?>? holdSec,
    Value<bool>? completed,
  }) {
    return SessionSetsTableCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      exerciseId: exerciseId ?? this.exerciseId,
      setNumber: setNumber ?? this.setNumber,
      reps: reps ?? this.reps,
      weightKg: weightKg ?? this.weightKg,
      holdSec: holdSec ?? this.holdSec,
      completed: completed ?? this.completed,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<int>(exerciseId.value);
    }
    if (setNumber.present) {
      map['set_number'] = Variable<int>(setNumber.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (holdSec.present) {
      map['hold_sec'] = Variable<int>(holdSec.value);
    }
    if (completed.present) {
      map['completed'] = Variable<bool>(completed.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionSetsTableCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('setNumber: $setNumber, ')
          ..write('reps: $reps, ')
          ..write('weightKg: $weightKg, ')
          ..write('holdSec: $holdSec, ')
          ..write('completed: $completed')
          ..write(')'))
        .toString();
  }
}

class $StretchSequencesTableTable extends StretchSequencesTable
    with TableInfo<$StretchSequencesTableTable, StretchSequencesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StretchSequencesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stretch_sequences';
  @override
  VerificationContext validateIntegrity(
    Insertable<StretchSequencesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StretchSequencesTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StretchSequencesTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $StretchSequencesTableTable createAlias(String alias) {
    return $StretchSequencesTableTable(attachedDatabase, alias);
  }
}

class StretchSequencesTableData extends DataClass
    implements Insertable<StretchSequencesTableData> {
  final int id;
  final String name;
  final DateTime createdAt;
  const StretchSequencesTableData({
    required this.id,
    required this.name,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  StretchSequencesTableCompanion toCompanion(bool nullToAbsent) {
    return StretchSequencesTableCompanion(
      id: Value(id),
      name: Value(name),
      createdAt: Value(createdAt),
    );
  }

  factory StretchSequencesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StretchSequencesTableData(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  StretchSequencesTableData copyWith({
    int? id,
    String? name,
    DateTime? createdAt,
  }) => StretchSequencesTableData(
    id: id ?? this.id,
    name: name ?? this.name,
    createdAt: createdAt ?? this.createdAt,
  );
  StretchSequencesTableData copyWithCompanion(
    StretchSequencesTableCompanion data,
  ) {
    return StretchSequencesTableData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StretchSequencesTableData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StretchSequencesTableData &&
          other.id == this.id &&
          other.name == this.name &&
          other.createdAt == this.createdAt);
}

class StretchSequencesTableCompanion
    extends UpdateCompanion<StretchSequencesTableData> {
  final Value<int> id;
  final Value<String> name;
  final Value<DateTime> createdAt;
  const StretchSequencesTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  StretchSequencesTableCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.createdAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<StretchSequencesTableData> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  StretchSequencesTableCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<DateTime>? createdAt,
  }) {
    return StretchSequencesTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StretchSequencesTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $StretchSequenceItemsTableTable extends StretchSequenceItemsTable
    with
        TableInfo<
          $StretchSequenceItemsTableTable,
          StretchSequenceItemsTableData
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StretchSequenceItemsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sequenceIdMeta = const VerificationMeta(
    'sequenceId',
  );
  @override
  late final GeneratedColumn<int> sequenceId = GeneratedColumn<int>(
    'sequence_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stretch_sequences (id)',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _holdSecMeta = const VerificationMeta(
    'holdSec',
  );
  @override
  late final GeneratedColumn<int> holdSec = GeneratedColumn<int>(
    'hold_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sequenceId,
    name,
    holdSec,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stretch_sequence_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<StretchSequenceItemsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('sequence_id')) {
      context.handle(
        _sequenceIdMeta,
        sequenceId.isAcceptableOrUnknown(data['sequence_id']!, _sequenceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sequenceIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('hold_sec')) {
      context.handle(
        _holdSecMeta,
        holdSec.isAcceptableOrUnknown(data['hold_sec']!, _holdSecMeta),
      );
    } else if (isInserting) {
      context.missing(_holdSecMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StretchSequenceItemsTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StretchSequenceItemsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sequenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      holdSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hold_sec'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $StretchSequenceItemsTableTable createAlias(String alias) {
    return $StretchSequenceItemsTableTable(attachedDatabase, alias);
  }
}

class StretchSequenceItemsTableData extends DataClass
    implements Insertable<StretchSequenceItemsTableData> {
  final int id;
  final int sequenceId;
  final String name;
  final int holdSec;
  final int sortOrder;
  const StretchSequenceItemsTableData({
    required this.id,
    required this.sequenceId,
    required this.name,
    required this.holdSec,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['sequence_id'] = Variable<int>(sequenceId);
    map['name'] = Variable<String>(name);
    map['hold_sec'] = Variable<int>(holdSec);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  StretchSequenceItemsTableCompanion toCompanion(bool nullToAbsent) {
    return StretchSequenceItemsTableCompanion(
      id: Value(id),
      sequenceId: Value(sequenceId),
      name: Value(name),
      holdSec: Value(holdSec),
      sortOrder: Value(sortOrder),
    );
  }

  factory StretchSequenceItemsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StretchSequenceItemsTableData(
      id: serializer.fromJson<int>(json['id']),
      sequenceId: serializer.fromJson<int>(json['sequenceId']),
      name: serializer.fromJson<String>(json['name']),
      holdSec: serializer.fromJson<int>(json['holdSec']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sequenceId': serializer.toJson<int>(sequenceId),
      'name': serializer.toJson<String>(name),
      'holdSec': serializer.toJson<int>(holdSec),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  StretchSequenceItemsTableData copyWith({
    int? id,
    int? sequenceId,
    String? name,
    int? holdSec,
    int? sortOrder,
  }) => StretchSequenceItemsTableData(
    id: id ?? this.id,
    sequenceId: sequenceId ?? this.sequenceId,
    name: name ?? this.name,
    holdSec: holdSec ?? this.holdSec,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  StretchSequenceItemsTableData copyWithCompanion(
    StretchSequenceItemsTableCompanion data,
  ) {
    return StretchSequenceItemsTableData(
      id: data.id.present ? data.id.value : this.id,
      sequenceId: data.sequenceId.present
          ? data.sequenceId.value
          : this.sequenceId,
      name: data.name.present ? data.name.value : this.name,
      holdSec: data.holdSec.present ? data.holdSec.value : this.holdSec,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StretchSequenceItemsTableData(')
          ..write('id: $id, ')
          ..write('sequenceId: $sequenceId, ')
          ..write('name: $name, ')
          ..write('holdSec: $holdSec, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, sequenceId, name, holdSec, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StretchSequenceItemsTableData &&
          other.id == this.id &&
          other.sequenceId == this.sequenceId &&
          other.name == this.name &&
          other.holdSec == this.holdSec &&
          other.sortOrder == this.sortOrder);
}

class StretchSequenceItemsTableCompanion
    extends UpdateCompanion<StretchSequenceItemsTableData> {
  final Value<int> id;
  final Value<int> sequenceId;
  final Value<String> name;
  final Value<int> holdSec;
  final Value<int> sortOrder;
  const StretchSequenceItemsTableCompanion({
    this.id = const Value.absent(),
    this.sequenceId = const Value.absent(),
    this.name = const Value.absent(),
    this.holdSec = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  StretchSequenceItemsTableCompanion.insert({
    this.id = const Value.absent(),
    required int sequenceId,
    required String name,
    required int holdSec,
    required int sortOrder,
  }) : sequenceId = Value(sequenceId),
       name = Value(name),
       holdSec = Value(holdSec),
       sortOrder = Value(sortOrder);
  static Insertable<StretchSequenceItemsTableData> custom({
    Expression<int>? id,
    Expression<int>? sequenceId,
    Expression<String>? name,
    Expression<int>? holdSec,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sequenceId != null) 'sequence_id': sequenceId,
      if (name != null) 'name': name,
      if (holdSec != null) 'hold_sec': holdSec,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  StretchSequenceItemsTableCompanion copyWith({
    Value<int>? id,
    Value<int>? sequenceId,
    Value<String>? name,
    Value<int>? holdSec,
    Value<int>? sortOrder,
  }) {
    return StretchSequenceItemsTableCompanion(
      id: id ?? this.id,
      sequenceId: sequenceId ?? this.sequenceId,
      name: name ?? this.name,
      holdSec: holdSec ?? this.holdSec,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sequenceId.present) {
      map['sequence_id'] = Variable<int>(sequenceId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (holdSec.present) {
      map['hold_sec'] = Variable<int>(holdSec.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StretchSequenceItemsTableCompanion(')
          ..write('id: $id, ')
          ..write('sequenceId: $sequenceId, ')
          ..write('name: $name, ')
          ..write('holdSec: $holdSec, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $AssessmentsTableTable extends AssessmentsTable
    with TableInfo<$AssessmentsTableTable, AssessmentsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssessmentsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<int> level = GeneratedColumn<int>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<int> rating = GeneratedColumn<int>(
    'rating',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _settledMeta = const VerificationMeta(
    'settled',
  );
  @override
  late final GeneratedColumn<bool> settled = GeneratedColumn<bool>(
    'settled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("settled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    level,
    rating,
    settled,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'assessments';
  @override
  VerificationContext validateIntegrity(
    Insertable<AssessmentsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    } else if (isInserting) {
      context.missing(_ratingMeta);
    }
    if (data.containsKey('settled')) {
      context.handle(
        _settledMeta,
        settled.isAcceptableOrUnknown(data['settled']!, _settledMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AssessmentsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AssessmentsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}level'],
      )!,
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rating'],
      )!,
      settled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}settled'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      )!,
    );
  }

  @override
  $AssessmentsTableTable createAlias(String alias) {
    return $AssessmentsTableTable(attachedDatabase, alias);
  }
}

class AssessmentsTableData extends DataClass
    implements Insertable<AssessmentsTableData> {
  final int id;
  final int level;
  final int rating;
  final bool settled;
  final DateTime completedAt;
  const AssessmentsTableData({
    required this.id,
    required this.level,
    required this.rating,
    required this.settled,
    required this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['level'] = Variable<int>(level);
    map['rating'] = Variable<int>(rating);
    map['settled'] = Variable<bool>(settled);
    map['completed_at'] = Variable<DateTime>(completedAt);
    return map;
  }

  AssessmentsTableCompanion toCompanion(bool nullToAbsent) {
    return AssessmentsTableCompanion(
      id: Value(id),
      level: Value(level),
      rating: Value(rating),
      settled: Value(settled),
      completedAt: Value(completedAt),
    );
  }

  factory AssessmentsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AssessmentsTableData(
      id: serializer.fromJson<int>(json['id']),
      level: serializer.fromJson<int>(json['level']),
      rating: serializer.fromJson<int>(json['rating']),
      settled: serializer.fromJson<bool>(json['settled']),
      completedAt: serializer.fromJson<DateTime>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'level': serializer.toJson<int>(level),
      'rating': serializer.toJson<int>(rating),
      'settled': serializer.toJson<bool>(settled),
      'completedAt': serializer.toJson<DateTime>(completedAt),
    };
  }

  AssessmentsTableData copyWith({
    int? id,
    int? level,
    int? rating,
    bool? settled,
    DateTime? completedAt,
  }) => AssessmentsTableData(
    id: id ?? this.id,
    level: level ?? this.level,
    rating: rating ?? this.rating,
    settled: settled ?? this.settled,
    completedAt: completedAt ?? this.completedAt,
  );
  AssessmentsTableData copyWithCompanion(AssessmentsTableCompanion data) {
    return AssessmentsTableData(
      id: data.id.present ? data.id.value : this.id,
      level: data.level.present ? data.level.value : this.level,
      rating: data.rating.present ? data.rating.value : this.rating,
      settled: data.settled.present ? data.settled.value : this.settled,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AssessmentsTableData(')
          ..write('id: $id, ')
          ..write('level: $level, ')
          ..write('rating: $rating, ')
          ..write('settled: $settled, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, level, rating, settled, completedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AssessmentsTableData &&
          other.id == this.id &&
          other.level == this.level &&
          other.rating == this.rating &&
          other.settled == this.settled &&
          other.completedAt == this.completedAt);
}

class AssessmentsTableCompanion extends UpdateCompanion<AssessmentsTableData> {
  final Value<int> id;
  final Value<int> level;
  final Value<int> rating;
  final Value<bool> settled;
  final Value<DateTime> completedAt;
  const AssessmentsTableCompanion({
    this.id = const Value.absent(),
    this.level = const Value.absent(),
    this.rating = const Value.absent(),
    this.settled = const Value.absent(),
    this.completedAt = const Value.absent(),
  });
  AssessmentsTableCompanion.insert({
    this.id = const Value.absent(),
    required int level,
    required int rating,
    this.settled = const Value.absent(),
    this.completedAt = const Value.absent(),
  }) : level = Value(level),
       rating = Value(rating);
  static Insertable<AssessmentsTableData> custom({
    Expression<int>? id,
    Expression<int>? level,
    Expression<int>? rating,
    Expression<bool>? settled,
    Expression<DateTime>? completedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (level != null) 'level': level,
      if (rating != null) 'rating': rating,
      if (settled != null) 'settled': settled,
      if (completedAt != null) 'completed_at': completedAt,
    });
  }

  AssessmentsTableCompanion copyWith({
    Value<int>? id,
    Value<int>? level,
    Value<int>? rating,
    Value<bool>? settled,
    Value<DateTime>? completedAt,
  }) {
    return AssessmentsTableCompanion(
      id: id ?? this.id,
      level: level ?? this.level,
      rating: rating ?? this.rating,
      settled: settled ?? this.settled,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (level.present) {
      map['level'] = Variable<int>(level.value);
    }
    if (rating.present) {
      map['rating'] = Variable<int>(rating.value);
    }
    if (settled.present) {
      map['settled'] = Variable<bool>(settled.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssessmentsTableCompanion(')
          ..write('id: $id, ')
          ..write('level: $level, ')
          ..write('rating: $rating, ')
          ..write('settled: $settled, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }
}

class $PlanRunsTableTable extends PlanRunsTable
    with TableInfo<$PlanRunsTableTable, PlanRunsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanRunsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _planKeyMeta = const VerificationMeta(
    'planKey',
  );
  @override
  late final GeneratedColumn<String> planKey = GeneratedColumn<String>(
    'plan_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('casual'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, planKey, startedAt, endedAt, mode];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_runs';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanRunsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('plan_key')) {
      context.handle(
        _planKeyMeta,
        planKey.isAcceptableOrUnknown(data['plan_key']!, _planKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_planKeyMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlanRunsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanRunsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      planKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_key'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
    );
  }

  @override
  $PlanRunsTableTable createAlias(String alias) {
    return $PlanRunsTableTable(attachedDatabase, alias);
  }
}

class PlanRunsTableData extends DataClass
    implements Insertable<PlanRunsTableData> {
  final int id;
  final String planKey;
  final DateTime startedAt;
  final DateTime? endedAt;

  /// A PlanMode name. Runs from before modes are casual.
  final String mode;
  const PlanRunsTableData({
    required this.id,
    required this.planKey,
    required this.startedAt,
    this.endedAt,
    required this.mode,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['plan_key'] = Variable<String>(planKey);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    map['mode'] = Variable<String>(mode);
    return map;
  }

  PlanRunsTableCompanion toCompanion(bool nullToAbsent) {
    return PlanRunsTableCompanion(
      id: Value(id),
      planKey: Value(planKey),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      mode: Value(mode),
    );
  }

  factory PlanRunsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanRunsTableData(
      id: serializer.fromJson<int>(json['id']),
      planKey: serializer.fromJson<String>(json['planKey']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
      mode: serializer.fromJson<String>(json['mode']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'planKey': serializer.toJson<String>(planKey),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
      'mode': serializer.toJson<String>(mode),
    };
  }

  PlanRunsTableData copyWith({
    int? id,
    String? planKey,
    DateTime? startedAt,
    Value<DateTime?> endedAt = const Value.absent(),
    String? mode,
  }) => PlanRunsTableData(
    id: id ?? this.id,
    planKey: planKey ?? this.planKey,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    mode: mode ?? this.mode,
  );
  PlanRunsTableData copyWithCompanion(PlanRunsTableCompanion data) {
    return PlanRunsTableData(
      id: data.id.present ? data.id.value : this.id,
      planKey: data.planKey.present ? data.planKey.value : this.planKey,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      mode: data.mode.present ? data.mode.value : this.mode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanRunsTableData(')
          ..write('id: $id, ')
          ..write('planKey: $planKey, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('mode: $mode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, planKey, startedAt, endedAt, mode);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanRunsTableData &&
          other.id == this.id &&
          other.planKey == this.planKey &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.mode == this.mode);
}

class PlanRunsTableCompanion extends UpdateCompanion<PlanRunsTableData> {
  final Value<int> id;
  final Value<String> planKey;
  final Value<DateTime> startedAt;
  final Value<DateTime?> endedAt;
  final Value<String> mode;
  const PlanRunsTableCompanion({
    this.id = const Value.absent(),
    this.planKey = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.mode = const Value.absent(),
  });
  PlanRunsTableCompanion.insert({
    this.id = const Value.absent(),
    required String planKey,
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.mode = const Value.absent(),
  }) : planKey = Value(planKey);
  static Insertable<PlanRunsTableData> custom({
    Expression<int>? id,
    Expression<String>? planKey,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<String>? mode,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (planKey != null) 'plan_key': planKey,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (mode != null) 'mode': mode,
    });
  }

  PlanRunsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? planKey,
    Value<DateTime>? startedAt,
    Value<DateTime?>? endedAt,
    Value<String>? mode,
  }) {
    return PlanRunsTableCompanion(
      id: id ?? this.id,
      planKey: planKey ?? this.planKey,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      mode: mode ?? this.mode,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (planKey.present) {
      map['plan_key'] = Variable<String>(planKey.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanRunsTableCompanion(')
          ..write('id: $id, ')
          ..write('planKey: $planKey, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('mode: $mode')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UserProfileTableTable userProfileTable = $UserProfileTableTable(
    this,
  );
  late final $ExercisesTableTable exercisesTable = $ExercisesTableTable(this);
  late final $EquipmentTableTable equipmentTable = $EquipmentTableTable(this);
  late final $PlacesTableTable placesTable = $PlacesTableTable(this);
  late final $RoutinesTableTable routinesTable = $RoutinesTableTable(this);
  late final $RoutineExercisesTableTable routineExercisesTable =
      $RoutineExercisesTableTable(this);
  late final $WorkoutSessionsTableTable workoutSessionsTable =
      $WorkoutSessionsTableTable(this);
  late final $SessionSetsTableTable sessionSetsTable = $SessionSetsTableTable(
    this,
  );
  late final $StretchSequencesTableTable stretchSequencesTable =
      $StretchSequencesTableTable(this);
  late final $StretchSequenceItemsTableTable stretchSequenceItemsTable =
      $StretchSequenceItemsTableTable(this);
  late final $AssessmentsTableTable assessmentsTable = $AssessmentsTableTable(
    this,
  );
  late final $PlanRunsTableTable planRunsTable = $PlanRunsTableTable(this);
  late final UserProfileDao userProfileDao = UserProfileDao(
    this as AppDatabase,
  );
  late final ExerciseDao exerciseDao = ExerciseDao(this as AppDatabase);
  late final PlaceDao placeDao = PlaceDao(this as AppDatabase);
  late final RoutineDao routineDao = RoutineDao(this as AppDatabase);
  late final SessionDao sessionDao = SessionDao(this as AppDatabase);
  late final StretchDao stretchDao = StretchDao(this as AppDatabase);
  late final AssessmentDao assessmentDao = AssessmentDao(this as AppDatabase);
  late final PlanDao planDao = PlanDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    userProfileTable,
    exercisesTable,
    equipmentTable,
    placesTable,
    routinesTable,
    routineExercisesTable,
    workoutSessionsTable,
    sessionSetsTable,
    stretchSequencesTable,
    stretchSequenceItemsTable,
    assessmentsTable,
    planRunsTable,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'places',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('routines', kind: UpdateKind.update)],
    ),
  ]);
}

typedef $$UserProfileTableTableCreateCompanionBuilder =
    UserProfileTableCompanion Function({
      Value<int> id,
      required String goal,
      required String why,
      required String level,
      required String equipment,
      required String stylePref,
      required String timePref,
      Value<DateTime> createdAt,
    });
typedef $$UserProfileTableTableUpdateCompanionBuilder =
    UserProfileTableCompanion Function({
      Value<int> id,
      Value<String> goal,
      Value<String> why,
      Value<String> level,
      Value<String> equipment,
      Value<String> stylePref,
      Value<String> timePref,
      Value<DateTime> createdAt,
    });

class $$UserProfileTableTableFilterComposer
    extends Composer<_$AppDatabase, $UserProfileTableTable> {
  $$UserProfileTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get goal => $composableBuilder(
    column: $table.goal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get why => $composableBuilder(
    column: $table.why,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stylePref => $composableBuilder(
    column: $table.stylePref,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timePref => $composableBuilder(
    column: $table.timePref,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserProfileTableTableOrderingComposer
    extends Composer<_$AppDatabase, $UserProfileTableTable> {
  $$UserProfileTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get goal => $composableBuilder(
    column: $table.goal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get why => $composableBuilder(
    column: $table.why,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stylePref => $composableBuilder(
    column: $table.stylePref,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timePref => $composableBuilder(
    column: $table.timePref,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserProfileTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserProfileTableTable> {
  $$UserProfileTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get goal =>
      $composableBuilder(column: $table.goal, builder: (column) => column);

  GeneratedColumn<String> get why =>
      $composableBuilder(column: $table.why, builder: (column) => column);

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get equipment =>
      $composableBuilder(column: $table.equipment, builder: (column) => column);

  GeneratedColumn<String> get stylePref =>
      $composableBuilder(column: $table.stylePref, builder: (column) => column);

  GeneratedColumn<String> get timePref =>
      $composableBuilder(column: $table.timePref, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$UserProfileTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserProfileTableTable,
          UserProfileTableData,
          $$UserProfileTableTableFilterComposer,
          $$UserProfileTableTableOrderingComposer,
          $$UserProfileTableTableAnnotationComposer,
          $$UserProfileTableTableCreateCompanionBuilder,
          $$UserProfileTableTableUpdateCompanionBuilder,
          (
            UserProfileTableData,
            BaseReferences<
              _$AppDatabase,
              $UserProfileTableTable,
              UserProfileTableData
            >,
          ),
          UserProfileTableData,
          PrefetchHooks Function()
        > {
  $$UserProfileTableTableTableManager(
    _$AppDatabase db,
    $UserProfileTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserProfileTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserProfileTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserProfileTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> goal = const Value.absent(),
                Value<String> why = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<String> equipment = const Value.absent(),
                Value<String> stylePref = const Value.absent(),
                Value<String> timePref = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => UserProfileTableCompanion(
                id: id,
                goal: goal,
                why: why,
                level: level,
                equipment: equipment,
                stylePref: stylePref,
                timePref: timePref,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String goal,
                required String why,
                required String level,
                required String equipment,
                required String stylePref,
                required String timePref,
                Value<DateTime> createdAt = const Value.absent(),
              }) => UserProfileTableCompanion.insert(
                id: id,
                goal: goal,
                why: why,
                level: level,
                equipment: equipment,
                stylePref: stylePref,
                timePref: timePref,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserProfileTableTable, UserProfileTableData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $UserProfileTableTable,
                    UserProfileTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserProfileTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserProfileTableTable,
      UserProfileTableData,
      $$UserProfileTableTableFilterComposer,
      $$UserProfileTableTableOrderingComposer,
      $$UserProfileTableTableAnnotationComposer,
      $$UserProfileTableTableCreateCompanionBuilder,
      $$UserProfileTableTableUpdateCompanionBuilder,
      (
        UserProfileTableData,
        BaseReferences<
          _$AppDatabase,
          $UserProfileTableTable,
          UserProfileTableData
        >,
      ),
      UserProfileTableData,
      PrefetchHooks Function()
    >;
typedef $$ExercisesTableTableCreateCompanionBuilder =
    ExercisesTableCompanion Function({
      Value<int> id,
      required String name,
      required String muscleGroups,
      required String equipment,
      required String style,
      required String instructions,
      Value<String?> imagePath,
      Value<bool> isHold,
      Value<bool> isPreset,
      Value<String> role,
      Value<String> tier,
      Value<String?> progressesTo,
      Value<int> requiredQty,
    });
typedef $$ExercisesTableTableUpdateCompanionBuilder =
    ExercisesTableCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> muscleGroups,
      Value<String> equipment,
      Value<String> style,
      Value<String> instructions,
      Value<String?> imagePath,
      Value<bool> isHold,
      Value<bool> isPreset,
      Value<String> role,
      Value<String> tier,
      Value<String?> progressesTo,
      Value<int> requiredQty,
    });

final class $$ExercisesTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ExercisesTableTable,
          ExercisesTableData
        > {
  $$ExercisesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $RoutineExercisesTableTable,
    List<RoutineExercisesTableData>
  >
  _routineExercisesTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.routineExercisesTable,
        aliasName: 'exercises__id__routine_exercises__exercise_id',
      );

  $$RoutineExercisesTableTableProcessedTableManager
  get routineExercisesTableRefs {
    final manager = $$RoutineExercisesTableTableTableManager(
      $_db,
      $_db.routineExercisesTable,
    ).filter((f) => f.exerciseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _routineExercisesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SessionSetsTableTable, List<SessionSetsTableData>>
  _sessionSetsTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sessionSetsTable,
    aliasName: 'exercises__id__session_sets__exercise_id',
  );

  $$SessionSetsTableTableProcessedTableManager get sessionSetsTableRefs {
    final manager = $$SessionSetsTableTableTableManager(
      $_db,
      $_db.sessionSetsTable,
    ).filter((f) => f.exerciseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _sessionSetsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExercisesTableTableFilterComposer
    extends Composer<_$AppDatabase, $ExercisesTableTable> {
  $$ExercisesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get muscleGroups => $composableBuilder(
    column: $table.muscleGroups,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get style => $composableBuilder(
    column: $table.style,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isHold => $composableBuilder(
    column: $table.isHold,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPreset => $composableBuilder(
    column: $table.isPreset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tier => $composableBuilder(
    column: $table.tier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get progressesTo => $composableBuilder(
    column: $table.progressesTo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get requiredQty => $composableBuilder(
    column: $table.requiredQty,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> routineExercisesTableRefs(
    Expression<bool> Function($$RoutineExercisesTableTableFilterComposer f) f,
  ) {
    final $$RoutineExercisesTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.routineExercisesTable,
          getReferencedColumn: (t) => t.exerciseId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RoutineExercisesTableTableFilterComposer(
                $db: $db,
                $table: $db.routineExercisesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> sessionSetsTableRefs(
    Expression<bool> Function($$SessionSetsTableTableFilterComposer f) f,
  ) {
    final $$SessionSetsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionSetsTable,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionSetsTableTableFilterComposer(
            $db: $db,
            $table: $db.sessionSetsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExercisesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ExercisesTableTable> {
  $$ExercisesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get muscleGroups => $composableBuilder(
    column: $table.muscleGroups,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get style => $composableBuilder(
    column: $table.style,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isHold => $composableBuilder(
    column: $table.isHold,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPreset => $composableBuilder(
    column: $table.isPreset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tier => $composableBuilder(
    column: $table.tier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get progressesTo => $composableBuilder(
    column: $table.progressesTo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get requiredQty => $composableBuilder(
    column: $table.requiredQty,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExercisesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExercisesTableTable> {
  $$ExercisesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get muscleGroups => $composableBuilder(
    column: $table.muscleGroups,
    builder: (column) => column,
  );

  GeneratedColumn<String> get equipment =>
      $composableBuilder(column: $table.equipment, builder: (column) => column);

  GeneratedColumn<String> get style =>
      $composableBuilder(column: $table.style, builder: (column) => column);

  GeneratedColumn<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<bool> get isHold =>
      $composableBuilder(column: $table.isHold, builder: (column) => column);

  GeneratedColumn<bool> get isPreset =>
      $composableBuilder(column: $table.isPreset, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get tier =>
      $composableBuilder(column: $table.tier, builder: (column) => column);

  GeneratedColumn<String> get progressesTo => $composableBuilder(
    column: $table.progressesTo,
    builder: (column) => column,
  );

  GeneratedColumn<int> get requiredQty => $composableBuilder(
    column: $table.requiredQty,
    builder: (column) => column,
  );

  Expression<T> routineExercisesTableRefs<T extends Object>(
    Expression<T> Function($$RoutineExercisesTableTableAnnotationComposer a) f,
  ) {
    final $$RoutineExercisesTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.routineExercisesTable,
          getReferencedColumn: (t) => t.exerciseId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RoutineExercisesTableTableAnnotationComposer(
                $db: $db,
                $table: $db.routineExercisesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> sessionSetsTableRefs<T extends Object>(
    Expression<T> Function($$SessionSetsTableTableAnnotationComposer a) f,
  ) {
    final $$SessionSetsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionSetsTable,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionSetsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionSetsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExercisesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExercisesTableTable,
          ExercisesTableData,
          $$ExercisesTableTableFilterComposer,
          $$ExercisesTableTableOrderingComposer,
          $$ExercisesTableTableAnnotationComposer,
          $$ExercisesTableTableCreateCompanionBuilder,
          $$ExercisesTableTableUpdateCompanionBuilder,
          (ExercisesTableData, $$ExercisesTableTableReferences),
          ExercisesTableData,
          PrefetchHooks Function({
            bool routineExercisesTableRefs,
            bool sessionSetsTableRefs,
          })
        > {
  $$ExercisesTableTableTableManager(
    _$AppDatabase db,
    $ExercisesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExercisesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExercisesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExercisesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> muscleGroups = const Value.absent(),
                Value<String> equipment = const Value.absent(),
                Value<String> style = const Value.absent(),
                Value<String> instructions = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<bool> isHold = const Value.absent(),
                Value<bool> isPreset = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> tier = const Value.absent(),
                Value<String?> progressesTo = const Value.absent(),
                Value<int> requiredQty = const Value.absent(),
              }) => ExercisesTableCompanion(
                id: id,
                name: name,
                muscleGroups: muscleGroups,
                equipment: equipment,
                style: style,
                instructions: instructions,
                imagePath: imagePath,
                isHold: isHold,
                isPreset: isPreset,
                role: role,
                tier: tier,
                progressesTo: progressesTo,
                requiredQty: requiredQty,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String muscleGroups,
                required String equipment,
                required String style,
                required String instructions,
                Value<String?> imagePath = const Value.absent(),
                Value<bool> isHold = const Value.absent(),
                Value<bool> isPreset = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> tier = const Value.absent(),
                Value<String?> progressesTo = const Value.absent(),
                Value<int> requiredQty = const Value.absent(),
              }) => ExercisesTableCompanion.insert(
                id: id,
                name: name,
                muscleGroups: muscleGroups,
                equipment: equipment,
                style: style,
                instructions: instructions,
                imagePath: imagePath,
                isHold: isHold,
                isPreset: isPreset,
                role: role,
                tier: tier,
                progressesTo: progressesTo,
                requiredQty: requiredQty,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExercisesTableTable, ExercisesTableData>(table),
                  $$ExercisesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                routineExercisesTableRefs = false,
                sessionSetsTableRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (routineExercisesTableRefs) db.routineExercisesTable,
                    if (sessionSetsTableRefs) db.sessionSetsTable,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (routineExercisesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          ExercisesTableData,
                          $ExercisesTableTable,
                          RoutineExercisesTableData,
                          $RoutineExercisesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExercisesTableTableReferences
                              ._routineExercisesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExercisesTableTableReferences(
                                db,
                                table,
                                p0,
                              ).routineExercisesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exercise_id',
                          typedResults: items,
                        ),
                      if (sessionSetsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          ExercisesTableData,
                          $ExercisesTableTable,
                          SessionSetsTableData,
                          $SessionSetsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExercisesTableTableReferences
                              ._sessionSetsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExercisesTableTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionSetsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exercise_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ExercisesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExercisesTableTable,
      ExercisesTableData,
      $$ExercisesTableTableFilterComposer,
      $$ExercisesTableTableOrderingComposer,
      $$ExercisesTableTableAnnotationComposer,
      $$ExercisesTableTableCreateCompanionBuilder,
      $$ExercisesTableTableUpdateCompanionBuilder,
      (ExercisesTableData, $$ExercisesTableTableReferences),
      ExercisesTableData,
      PrefetchHooks Function({
        bool routineExercisesTableRefs,
        bool sessionSetsTableRefs,
      })
    >;
typedef $$EquipmentTableTableCreateCompanionBuilder =
    EquipmentTableCompanion Function({
      Value<int> id,
      required String name,
      Value<bool> isPreset,
    });
typedef $$EquipmentTableTableUpdateCompanionBuilder =
    EquipmentTableCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<bool> isPreset,
    });

class $$EquipmentTableTableFilterComposer
    extends Composer<_$AppDatabase, $EquipmentTableTable> {
  $$EquipmentTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPreset => $composableBuilder(
    column: $table.isPreset,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EquipmentTableTableOrderingComposer
    extends Composer<_$AppDatabase, $EquipmentTableTable> {
  $$EquipmentTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPreset => $composableBuilder(
    column: $table.isPreset,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EquipmentTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $EquipmentTableTable> {
  $$EquipmentTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get isPreset =>
      $composableBuilder(column: $table.isPreset, builder: (column) => column);
}

class $$EquipmentTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EquipmentTableTable,
          EquipmentTableData,
          $$EquipmentTableTableFilterComposer,
          $$EquipmentTableTableOrderingComposer,
          $$EquipmentTableTableAnnotationComposer,
          $$EquipmentTableTableCreateCompanionBuilder,
          $$EquipmentTableTableUpdateCompanionBuilder,
          (
            EquipmentTableData,
            BaseReferences<
              _$AppDatabase,
              $EquipmentTableTable,
              EquipmentTableData
            >,
          ),
          EquipmentTableData,
          PrefetchHooks Function()
        > {
  $$EquipmentTableTableTableManager(
    _$AppDatabase db,
    $EquipmentTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EquipmentTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EquipmentTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EquipmentTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> isPreset = const Value.absent(),
              }) => EquipmentTableCompanion(
                id: id,
                name: name,
                isPreset: isPreset,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<bool> isPreset = const Value.absent(),
              }) => EquipmentTableCompanion.insert(
                id: id,
                name: name,
                isPreset: isPreset,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EquipmentTableTable, EquipmentTableData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $EquipmentTableTable,
                    EquipmentTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EquipmentTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EquipmentTableTable,
      EquipmentTableData,
      $$EquipmentTableTableFilterComposer,
      $$EquipmentTableTableOrderingComposer,
      $$EquipmentTableTableAnnotationComposer,
      $$EquipmentTableTableCreateCompanionBuilder,
      $$EquipmentTableTableUpdateCompanionBuilder,
      (
        EquipmentTableData,
        BaseReferences<_$AppDatabase, $EquipmentTableTable, EquipmentTableData>,
      ),
      EquipmentTableData,
      PrefetchHooks Function()
    >;
typedef $$PlacesTableTableCreateCompanionBuilder =
    PlacesTableCompanion Function({
      Value<int> id,
      required String name,
      required String equipment,
      Value<int> lastUsed,
    });
typedef $$PlacesTableTableUpdateCompanionBuilder =
    PlacesTableCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> equipment,
      Value<int> lastUsed,
    });

final class $$PlacesTableTableReferences
    extends BaseReferences<_$AppDatabase, $PlacesTableTable, PlacesTableData> {
  $$PlacesTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RoutinesTableTable, List<RoutinesTableData>>
  _routinesTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.routinesTable,
    aliasName: 'places__id__routines__place_id',
  );

  $$RoutinesTableTableProcessedTableManager get routinesTableRefs {
    final manager = $$RoutinesTableTableTableManager(
      $_db,
      $_db.routinesTable,
    ).filter((f) => f.placeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_routinesTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PlacesTableTableFilterComposer
    extends Composer<_$AppDatabase, $PlacesTableTable> {
  $$PlacesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastUsed => $composableBuilder(
    column: $table.lastUsed,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> routinesTableRefs(
    Expression<bool> Function($$RoutinesTableTableFilterComposer f) f,
  ) {
    final $$RoutinesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routinesTable,
      getReferencedColumn: (t) => t.placeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableTableFilterComposer(
            $db: $db,
            $table: $db.routinesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlacesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $PlacesTableTable> {
  $$PlacesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastUsed => $composableBuilder(
    column: $table.lastUsed,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlacesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlacesTableTable> {
  $$PlacesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get equipment =>
      $composableBuilder(column: $table.equipment, builder: (column) => column);

  GeneratedColumn<int> get lastUsed =>
      $composableBuilder(column: $table.lastUsed, builder: (column) => column);

  Expression<T> routinesTableRefs<T extends Object>(
    Expression<T> Function($$RoutinesTableTableAnnotationComposer a) f,
  ) {
    final $$RoutinesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routinesTable,
      getReferencedColumn: (t) => t.placeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.routinesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlacesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlacesTableTable,
          PlacesTableData,
          $$PlacesTableTableFilterComposer,
          $$PlacesTableTableOrderingComposer,
          $$PlacesTableTableAnnotationComposer,
          $$PlacesTableTableCreateCompanionBuilder,
          $$PlacesTableTableUpdateCompanionBuilder,
          (PlacesTableData, $$PlacesTableTableReferences),
          PlacesTableData,
          PrefetchHooks Function({bool routinesTableRefs})
        > {
  $$PlacesTableTableTableManager(_$AppDatabase db, $PlacesTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlacesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlacesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlacesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> equipment = const Value.absent(),
                Value<int> lastUsed = const Value.absent(),
              }) => PlacesTableCompanion(
                id: id,
                name: name,
                equipment: equipment,
                lastUsed: lastUsed,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String equipment,
                Value<int> lastUsed = const Value.absent(),
              }) => PlacesTableCompanion.insert(
                id: id,
                name: name,
                equipment: equipment,
                lastUsed: lastUsed,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlacesTableTable, PlacesTableData>(table),
                  $$PlacesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({routinesTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (routinesTableRefs) db.routinesTable,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (routinesTableRefs)
                    await $_getPrefetchedDataByColumns<
                      PlacesTableData,
                      $PlacesTableTable,
                      RoutinesTableData,
                      $RoutinesTableTable
                    >(
                      currentTable: table,
                      referencedTable: $$PlacesTableTableReferences
                          ._routinesTableRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$PlacesTableTableReferences(
                            db,
                            table,
                            p0,
                          ).routinesTableRefs,
                      currentColumn: 'id',
                      referencedColumn: 'place_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PlacesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlacesTableTable,
      PlacesTableData,
      $$PlacesTableTableFilterComposer,
      $$PlacesTableTableOrderingComposer,
      $$PlacesTableTableAnnotationComposer,
      $$PlacesTableTableCreateCompanionBuilder,
      $$PlacesTableTableUpdateCompanionBuilder,
      (PlacesTableData, $$PlacesTableTableReferences),
      PlacesTableData,
      PrefetchHooks Function({bool routinesTableRefs})
    >;
typedef $$RoutinesTableTableCreateCompanionBuilder =
    RoutinesTableCompanion Function({
      Value<int> id,
      required String name,
      required String description,
      required String source,
      required String style,
      required String goal,
      required String level,
      required String equipment,
      required int estimatedMinutes,
      Value<int?> placeId,
      Value<DateTime> createdAt,
      Value<int?> planRunId,
      Value<int?> planStep,
    });
typedef $$RoutinesTableTableUpdateCompanionBuilder =
    RoutinesTableCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> description,
      Value<String> source,
      Value<String> style,
      Value<String> goal,
      Value<String> level,
      Value<String> equipment,
      Value<int> estimatedMinutes,
      Value<int?> placeId,
      Value<DateTime> createdAt,
      Value<int?> planRunId,
      Value<int?> planStep,
    });

final class $$RoutinesTableTableReferences
    extends
        BaseReferences<_$AppDatabase, $RoutinesTableTable, RoutinesTableData> {
  $$RoutinesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PlacesTableTable _placeIdTable(_$AppDatabase db) =>
      db.placesTable.createAlias('routines__place_id__places__id');

  $$PlacesTableTableProcessedTableManager? get placeId {
    final $_column = $_itemColumn<int>('place_id');
    if ($_column == null) return null;
    final manager = $$PlacesTableTableTableManager(
      $_db,
      $_db.placesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_placeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $RoutineExercisesTableTable,
    List<RoutineExercisesTableData>
  >
  _routineExercisesTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.routineExercisesTable,
        aliasName: 'routines__id__routine_exercises__routine_id',
      );

  $$RoutineExercisesTableTableProcessedTableManager
  get routineExercisesTableRefs {
    final manager = $$RoutineExercisesTableTableTableManager(
      $_db,
      $_db.routineExercisesTable,
    ).filter((f) => f.routineId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _routineExercisesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $WorkoutSessionsTableTable,
    List<WorkoutSessionsTableData>
  >
  _workoutSessionsTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.workoutSessionsTable,
        aliasName: 'routines__id__workout_sessions__routine_id',
      );

  $$WorkoutSessionsTableTableProcessedTableManager
  get workoutSessionsTableRefs {
    final manager = $$WorkoutSessionsTableTableTableManager(
      $_db,
      $_db.workoutSessionsTable,
    ).filter((f) => f.routineId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _workoutSessionsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RoutinesTableTableFilterComposer
    extends Composer<_$AppDatabase, $RoutinesTableTable> {
  $$RoutinesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get style => $composableBuilder(
    column: $table.style,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get goal => $composableBuilder(
    column: $table.goal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get estimatedMinutes => $composableBuilder(
    column: $table.estimatedMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get planRunId => $composableBuilder(
    column: $table.planRunId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get planStep => $composableBuilder(
    column: $table.planStep,
    builder: (column) => ColumnFilters(column),
  );

  $$PlacesTableTableFilterComposer get placeId {
    final $$PlacesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.placeId,
      referencedTable: $db.placesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlacesTableTableFilterComposer(
            $db: $db,
            $table: $db.placesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> routineExercisesTableRefs(
    Expression<bool> Function($$RoutineExercisesTableTableFilterComposer f) f,
  ) {
    final $$RoutineExercisesTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.routineExercisesTable,
          getReferencedColumn: (t) => t.routineId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RoutineExercisesTableTableFilterComposer(
                $db: $db,
                $table: $db.routineExercisesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> workoutSessionsTableRefs(
    Expression<bool> Function($$WorkoutSessionsTableTableFilterComposer f) f,
  ) {
    final $$WorkoutSessionsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutSessionsTable,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableTableFilterComposer(
            $db: $db,
            $table: $db.workoutSessionsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RoutinesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $RoutinesTableTable> {
  $$RoutinesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get style => $composableBuilder(
    column: $table.style,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get goal => $composableBuilder(
    column: $table.goal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get estimatedMinutes => $composableBuilder(
    column: $table.estimatedMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get planRunId => $composableBuilder(
    column: $table.planRunId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get planStep => $composableBuilder(
    column: $table.planStep,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlacesTableTableOrderingComposer get placeId {
    final $$PlacesTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.placeId,
      referencedTable: $db.placesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlacesTableTableOrderingComposer(
            $db: $db,
            $table: $db.placesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutinesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoutinesTableTable> {
  $$RoutinesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get style =>
      $composableBuilder(column: $table.style, builder: (column) => column);

  GeneratedColumn<String> get goal =>
      $composableBuilder(column: $table.goal, builder: (column) => column);

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get equipment =>
      $composableBuilder(column: $table.equipment, builder: (column) => column);

  GeneratedColumn<int> get estimatedMinutes => $composableBuilder(
    column: $table.estimatedMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get planRunId =>
      $composableBuilder(column: $table.planRunId, builder: (column) => column);

  GeneratedColumn<int> get planStep =>
      $composableBuilder(column: $table.planStep, builder: (column) => column);

  $$PlacesTableTableAnnotationComposer get placeId {
    final $$PlacesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.placeId,
      referencedTable: $db.placesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlacesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.placesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> routineExercisesTableRefs<T extends Object>(
    Expression<T> Function($$RoutineExercisesTableTableAnnotationComposer a) f,
  ) {
    final $$RoutineExercisesTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.routineExercisesTable,
          getReferencedColumn: (t) => t.routineId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RoutineExercisesTableTableAnnotationComposer(
                $db: $db,
                $table: $db.routineExercisesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> workoutSessionsTableRefs<T extends Object>(
    Expression<T> Function($$WorkoutSessionsTableTableAnnotationComposer a) f,
  ) {
    final $$WorkoutSessionsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.workoutSessionsTable,
          getReferencedColumn: (t) => t.routineId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorkoutSessionsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.workoutSessionsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$RoutinesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoutinesTableTable,
          RoutinesTableData,
          $$RoutinesTableTableFilterComposer,
          $$RoutinesTableTableOrderingComposer,
          $$RoutinesTableTableAnnotationComposer,
          $$RoutinesTableTableCreateCompanionBuilder,
          $$RoutinesTableTableUpdateCompanionBuilder,
          (RoutinesTableData, $$RoutinesTableTableReferences),
          RoutinesTableData,
          PrefetchHooks Function({
            bool placeId,
            bool routineExercisesTableRefs,
            bool workoutSessionsTableRefs,
          })
        > {
  $$RoutinesTableTableTableManager(_$AppDatabase db, $RoutinesTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutinesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoutinesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoutinesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> style = const Value.absent(),
                Value<String> goal = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<String> equipment = const Value.absent(),
                Value<int> estimatedMinutes = const Value.absent(),
                Value<int?> placeId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int?> planRunId = const Value.absent(),
                Value<int?> planStep = const Value.absent(),
              }) => RoutinesTableCompanion(
                id: id,
                name: name,
                description: description,
                source: source,
                style: style,
                goal: goal,
                level: level,
                equipment: equipment,
                estimatedMinutes: estimatedMinutes,
                placeId: placeId,
                createdAt: createdAt,
                planRunId: planRunId,
                planStep: planStep,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String description,
                required String source,
                required String style,
                required String goal,
                required String level,
                required String equipment,
                required int estimatedMinutes,
                Value<int?> placeId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int?> planRunId = const Value.absent(),
                Value<int?> planStep = const Value.absent(),
              }) => RoutinesTableCompanion.insert(
                id: id,
                name: name,
                description: description,
                source: source,
                style: style,
                goal: goal,
                level: level,
                equipment: equipment,
                estimatedMinutes: estimatedMinutes,
                placeId: placeId,
                createdAt: createdAt,
                planRunId: planRunId,
                planStep: planStep,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoutinesTableTable, RoutinesTableData>(table),
                  $$RoutinesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                placeId = false,
                routineExercisesTableRefs = false,
                workoutSessionsTableRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (routineExercisesTableRefs) db.routineExercisesTable,
                    if (workoutSessionsTableRefs) db.workoutSessionsTable,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (placeId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.placeId,
                                    referencedTable:
                                        $$RoutinesTableTableReferences
                                            ._placeIdTable(db),
                                    referencedColumn:
                                        $$RoutinesTableTableReferences
                                            ._placeIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (routineExercisesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          RoutinesTableData,
                          $RoutinesTableTable,
                          RoutineExercisesTableData,
                          $RoutineExercisesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$RoutinesTableTableReferences
                              ._routineExercisesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RoutinesTableTableReferences(
                                db,
                                table,
                                p0,
                              ).routineExercisesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'routine_id',
                          typedResults: items,
                        ),
                      if (workoutSessionsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          RoutinesTableData,
                          $RoutinesTableTable,
                          WorkoutSessionsTableData,
                          $WorkoutSessionsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$RoutinesTableTableReferences
                              ._workoutSessionsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RoutinesTableTableReferences(
                                db,
                                table,
                                p0,
                              ).workoutSessionsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'routine_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$RoutinesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoutinesTableTable,
      RoutinesTableData,
      $$RoutinesTableTableFilterComposer,
      $$RoutinesTableTableOrderingComposer,
      $$RoutinesTableTableAnnotationComposer,
      $$RoutinesTableTableCreateCompanionBuilder,
      $$RoutinesTableTableUpdateCompanionBuilder,
      (RoutinesTableData, $$RoutinesTableTableReferences),
      RoutinesTableData,
      PrefetchHooks Function({
        bool placeId,
        bool routineExercisesTableRefs,
        bool workoutSessionsTableRefs,
      })
    >;
typedef $$RoutineExercisesTableTableCreateCompanionBuilder =
    RoutineExercisesTableCompanion Function({
      Value<int> id,
      required int routineId,
      required int exerciseId,
      Value<int> sets,
      Value<int?> reps,
      Value<int?> durationSec,
      Value<int> restSec,
      required int sortOrder,
    });
typedef $$RoutineExercisesTableTableUpdateCompanionBuilder =
    RoutineExercisesTableCompanion Function({
      Value<int> id,
      Value<int> routineId,
      Value<int> exerciseId,
      Value<int> sets,
      Value<int?> reps,
      Value<int?> durationSec,
      Value<int> restSec,
      Value<int> sortOrder,
    });

final class $$RoutineExercisesTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $RoutineExercisesTableTable,
          RoutineExercisesTableData
        > {
  $$RoutineExercisesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RoutinesTableTable _routineIdTable(_$AppDatabase db) => db
      .routinesTable
      .createAlias('routine_exercises__routine_id__routines__id');

  $$RoutinesTableTableProcessedTableManager get routineId {
    final $_column = $_itemColumn<int>('routine_id')!;

    final manager = $$RoutinesTableTableTableManager(
      $_db,
      $_db.routinesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExercisesTableTable _exerciseIdTable(_$AppDatabase db) => db
      .exercisesTable
      .createAlias('routine_exercises__exercise_id__exercises__id');

  $$ExercisesTableTableProcessedTableManager get exerciseId {
    final $_column = $_itemColumn<int>('exercise_id')!;

    final manager = $$ExercisesTableTableTableManager(
      $_db,
      $_db.exercisesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_exerciseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RoutineExercisesTableTableFilterComposer
    extends Composer<_$AppDatabase, $RoutineExercisesTableTable> {
  $$RoutineExercisesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sets => $composableBuilder(
    column: $table.sets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restSec => $composableBuilder(
    column: $table.restSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$RoutinesTableTableFilterComposer get routineId {
    final $$RoutinesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routinesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableTableFilterComposer(
            $db: $db,
            $table: $db.routinesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableTableFilterComposer get exerciseId {
    final $$ExercisesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercisesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableTableFilterComposer(
            $db: $db,
            $table: $db.exercisesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineExercisesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $RoutineExercisesTableTable> {
  $$RoutineExercisesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sets => $composableBuilder(
    column: $table.sets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restSec => $composableBuilder(
    column: $table.restSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$RoutinesTableTableOrderingComposer get routineId {
    final $$RoutinesTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routinesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableTableOrderingComposer(
            $db: $db,
            $table: $db.routinesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableTableOrderingComposer get exerciseId {
    final $$ExercisesTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercisesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableTableOrderingComposer(
            $db: $db,
            $table: $db.exercisesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineExercisesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoutineExercisesTableTable> {
  $$RoutineExercisesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get sets =>
      $composableBuilder(column: $table.sets, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => column,
  );

  GeneratedColumn<int> get restSec =>
      $composableBuilder(column: $table.restSec, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$RoutinesTableTableAnnotationComposer get routineId {
    final $$RoutinesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routinesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.routinesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableTableAnnotationComposer get exerciseId {
    final $$ExercisesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercisesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.exercisesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineExercisesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoutineExercisesTableTable,
          RoutineExercisesTableData,
          $$RoutineExercisesTableTableFilterComposer,
          $$RoutineExercisesTableTableOrderingComposer,
          $$RoutineExercisesTableTableAnnotationComposer,
          $$RoutineExercisesTableTableCreateCompanionBuilder,
          $$RoutineExercisesTableTableUpdateCompanionBuilder,
          (RoutineExercisesTableData, $$RoutineExercisesTableTableReferences),
          RoutineExercisesTableData,
          PrefetchHooks Function({bool routineId, bool exerciseId})
        > {
  $$RoutineExercisesTableTableTableManager(
    _$AppDatabase db,
    $RoutineExercisesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutineExercisesTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$RoutineExercisesTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$RoutineExercisesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> routineId = const Value.absent(),
                Value<int> exerciseId = const Value.absent(),
                Value<int> sets = const Value.absent(),
                Value<int?> reps = const Value.absent(),
                Value<int?> durationSec = const Value.absent(),
                Value<int> restSec = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => RoutineExercisesTableCompanion(
                id: id,
                routineId: routineId,
                exerciseId: exerciseId,
                sets: sets,
                reps: reps,
                durationSec: durationSec,
                restSec: restSec,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int routineId,
                required int exerciseId,
                Value<int> sets = const Value.absent(),
                Value<int?> reps = const Value.absent(),
                Value<int?> durationSec = const Value.absent(),
                Value<int> restSec = const Value.absent(),
                required int sortOrder,
              }) => RoutineExercisesTableCompanion.insert(
                id: id,
                routineId: routineId,
                exerciseId: exerciseId,
                sets: sets,
                reps: reps,
                durationSec: durationSec,
                restSec: restSec,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $RoutineExercisesTableTable,
                    RoutineExercisesTableData
                  >(table),
                  $$RoutineExercisesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({routineId = false, exerciseId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (routineId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.routineId,
                                referencedTable:
                                    $$RoutineExercisesTableTableReferences
                                        ._routineIdTable(db),
                                referencedColumn:
                                    $$RoutineExercisesTableTableReferences
                                        ._routineIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (exerciseId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.exerciseId,
                                referencedTable:
                                    $$RoutineExercisesTableTableReferences
                                        ._exerciseIdTable(db),
                                referencedColumn:
                                    $$RoutineExercisesTableTableReferences
                                        ._exerciseIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RoutineExercisesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoutineExercisesTableTable,
      RoutineExercisesTableData,
      $$RoutineExercisesTableTableFilterComposer,
      $$RoutineExercisesTableTableOrderingComposer,
      $$RoutineExercisesTableTableAnnotationComposer,
      $$RoutineExercisesTableTableCreateCompanionBuilder,
      $$RoutineExercisesTableTableUpdateCompanionBuilder,
      (RoutineExercisesTableData, $$RoutineExercisesTableTableReferences),
      RoutineExercisesTableData,
      PrefetchHooks Function({bool routineId, bool exerciseId})
    >;
typedef $$WorkoutSessionsTableTableCreateCompanionBuilder =
    WorkoutSessionsTableCompanion Function({
      Value<int> id,
      required int routineId,
      required DateTime startedAt,
      Value<DateTime?> completedAt,
    });
typedef $$WorkoutSessionsTableTableUpdateCompanionBuilder =
    WorkoutSessionsTableCompanion Function({
      Value<int> id,
      Value<int> routineId,
      Value<DateTime> startedAt,
      Value<DateTime?> completedAt,
    });

final class $$WorkoutSessionsTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $WorkoutSessionsTableTable,
          WorkoutSessionsTableData
        > {
  $$WorkoutSessionsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RoutinesTableTable _routineIdTable(_$AppDatabase db) => db
      .routinesTable
      .createAlias('workout_sessions__routine_id__routines__id');

  $$RoutinesTableTableProcessedTableManager get routineId {
    final $_column = $_itemColumn<int>('routine_id')!;

    final manager = $$RoutinesTableTableTableManager(
      $_db,
      $_db.routinesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SessionSetsTableTable, List<SessionSetsTableData>>
  _sessionSetsTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sessionSetsTable,
    aliasName: 'workout_sessions__id__session_sets__session_id',
  );

  $$SessionSetsTableTableProcessedTableManager get sessionSetsTableRefs {
    final manager = $$SessionSetsTableTableTableManager(
      $_db,
      $_db.sessionSetsTable,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _sessionSetsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkoutSessionsTableTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutSessionsTableTable> {
  $$WorkoutSessionsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$RoutinesTableTableFilterComposer get routineId {
    final $$RoutinesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routinesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableTableFilterComposer(
            $db: $db,
            $table: $db.routinesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> sessionSetsTableRefs(
    Expression<bool> Function($$SessionSetsTableTableFilterComposer f) f,
  ) {
    final $$SessionSetsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionSetsTable,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionSetsTableTableFilterComposer(
            $db: $db,
            $table: $db.sessionSetsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutSessionsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutSessionsTableTable> {
  $$WorkoutSessionsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$RoutinesTableTableOrderingComposer get routineId {
    final $$RoutinesTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routinesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableTableOrderingComposer(
            $db: $db,
            $table: $db.routinesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutSessionsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutSessionsTableTable> {
  $$WorkoutSessionsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  $$RoutinesTableTableAnnotationComposer get routineId {
    final $$RoutinesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routinesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.routinesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> sessionSetsTableRefs<T extends Object>(
    Expression<T> Function($$SessionSetsTableTableAnnotationComposer a) f,
  ) {
    final $$SessionSetsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionSetsTable,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionSetsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionSetsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutSessionsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutSessionsTableTable,
          WorkoutSessionsTableData,
          $$WorkoutSessionsTableTableFilterComposer,
          $$WorkoutSessionsTableTableOrderingComposer,
          $$WorkoutSessionsTableTableAnnotationComposer,
          $$WorkoutSessionsTableTableCreateCompanionBuilder,
          $$WorkoutSessionsTableTableUpdateCompanionBuilder,
          (WorkoutSessionsTableData, $$WorkoutSessionsTableTableReferences),
          WorkoutSessionsTableData,
          PrefetchHooks Function({bool routineId, bool sessionSetsTableRefs})
        > {
  $$WorkoutSessionsTableTableTableManager(
    _$AppDatabase db,
    $WorkoutSessionsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutSessionsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutSessionsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$WorkoutSessionsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> routineId = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
              }) => WorkoutSessionsTableCompanion(
                id: id,
                routineId: routineId,
                startedAt: startedAt,
                completedAt: completedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int routineId,
                required DateTime startedAt,
                Value<DateTime?> completedAt = const Value.absent(),
              }) => WorkoutSessionsTableCompanion.insert(
                id: id,
                routineId: routineId,
                startedAt: startedAt,
                completedAt: completedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $WorkoutSessionsTableTable,
                    WorkoutSessionsTableData
                  >(table),
                  $$WorkoutSessionsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({routineId = false, sessionSetsTableRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (sessionSetsTableRefs) db.sessionSetsTable,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (routineId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.routineId,
                                    referencedTable:
                                        $$WorkoutSessionsTableTableReferences
                                            ._routineIdTable(db),
                                    referencedColumn:
                                        $$WorkoutSessionsTableTableReferences
                                            ._routineIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (sessionSetsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          WorkoutSessionsTableData,
                          $WorkoutSessionsTableTable,
                          SessionSetsTableData,
                          $SessionSetsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutSessionsTableTableReferences
                              ._sessionSetsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutSessionsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionSetsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WorkoutSessionsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutSessionsTableTable,
      WorkoutSessionsTableData,
      $$WorkoutSessionsTableTableFilterComposer,
      $$WorkoutSessionsTableTableOrderingComposer,
      $$WorkoutSessionsTableTableAnnotationComposer,
      $$WorkoutSessionsTableTableCreateCompanionBuilder,
      $$WorkoutSessionsTableTableUpdateCompanionBuilder,
      (WorkoutSessionsTableData, $$WorkoutSessionsTableTableReferences),
      WorkoutSessionsTableData,
      PrefetchHooks Function({bool routineId, bool sessionSetsTableRefs})
    >;
typedef $$SessionSetsTableTableCreateCompanionBuilder =
    SessionSetsTableCompanion Function({
      Value<int> id,
      required int sessionId,
      required int exerciseId,
      required int setNumber,
      Value<int?> reps,
      Value<double?> weightKg,
      Value<int?> holdSec,
      Value<bool> completed,
    });
typedef $$SessionSetsTableTableUpdateCompanionBuilder =
    SessionSetsTableCompanion Function({
      Value<int> id,
      Value<int> sessionId,
      Value<int> exerciseId,
      Value<int> setNumber,
      Value<int?> reps,
      Value<double?> weightKg,
      Value<int?> holdSec,
      Value<bool> completed,
    });

final class $$SessionSetsTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $SessionSetsTableTable,
          SessionSetsTableData
        > {
  $$SessionSetsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkoutSessionsTableTable _sessionIdTable(_$AppDatabase db) => db
      .workoutSessionsTable
      .createAlias('session_sets__session_id__workout_sessions__id');

  $$WorkoutSessionsTableTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<int>('session_id')!;

    final manager = $$WorkoutSessionsTableTableTableManager(
      $_db,
      $_db.workoutSessionsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExercisesTableTable _exerciseIdTable(_$AppDatabase db) =>
      db.exercisesTable.createAlias('session_sets__exercise_id__exercises__id');

  $$ExercisesTableTableProcessedTableManager get exerciseId {
    final $_column = $_itemColumn<int>('exercise_id')!;

    final manager = $$ExercisesTableTableTableManager(
      $_db,
      $_db.exercisesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_exerciseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SessionSetsTableTableFilterComposer
    extends Composer<_$AppDatabase, $SessionSetsTableTable> {
  $$SessionSetsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get setNumber => $composableBuilder(
    column: $table.setNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get holdSec => $composableBuilder(
    column: $table.holdSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutSessionsTableTableFilterComposer get sessionId {
    final $$WorkoutSessionsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSessionsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableTableFilterComposer(
            $db: $db,
            $table: $db.workoutSessionsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableTableFilterComposer get exerciseId {
    final $$ExercisesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercisesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableTableFilterComposer(
            $db: $db,
            $table: $db.exercisesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionSetsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionSetsTableTable> {
  $$SessionSetsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get setNumber => $composableBuilder(
    column: $table.setNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get holdSec => $composableBuilder(
    column: $table.holdSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutSessionsTableTableOrderingComposer get sessionId {
    final $$WorkoutSessionsTableTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sessionId,
          referencedTable: $db.workoutSessionsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorkoutSessionsTableTableOrderingComposer(
                $db: $db,
                $table: $db.workoutSessionsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$ExercisesTableTableOrderingComposer get exerciseId {
    final $$ExercisesTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercisesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableTableOrderingComposer(
            $db: $db,
            $table: $db.exercisesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionSetsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionSetsTableTable> {
  $$SessionSetsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get setNumber =>
      $composableBuilder(column: $table.setNumber, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<int> get holdSec =>
      $composableBuilder(column: $table.holdSec, builder: (column) => column);

  GeneratedColumn<bool> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => column);

  $$WorkoutSessionsTableTableAnnotationComposer get sessionId {
    final $$WorkoutSessionsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sessionId,
          referencedTable: $db.workoutSessionsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorkoutSessionsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.workoutSessionsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$ExercisesTableTableAnnotationComposer get exerciseId {
    final $$ExercisesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercisesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.exercisesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionSetsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionSetsTableTable,
          SessionSetsTableData,
          $$SessionSetsTableTableFilterComposer,
          $$SessionSetsTableTableOrderingComposer,
          $$SessionSetsTableTableAnnotationComposer,
          $$SessionSetsTableTableCreateCompanionBuilder,
          $$SessionSetsTableTableUpdateCompanionBuilder,
          (SessionSetsTableData, $$SessionSetsTableTableReferences),
          SessionSetsTableData,
          PrefetchHooks Function({bool sessionId, bool exerciseId})
        > {
  $$SessionSetsTableTableTableManager(
    _$AppDatabase db,
    $SessionSetsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionSetsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionSetsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionSetsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sessionId = const Value.absent(),
                Value<int> exerciseId = const Value.absent(),
                Value<int> setNumber = const Value.absent(),
                Value<int?> reps = const Value.absent(),
                Value<double?> weightKg = const Value.absent(),
                Value<int?> holdSec = const Value.absent(),
                Value<bool> completed = const Value.absent(),
              }) => SessionSetsTableCompanion(
                id: id,
                sessionId: sessionId,
                exerciseId: exerciseId,
                setNumber: setNumber,
                reps: reps,
                weightKg: weightKg,
                holdSec: holdSec,
                completed: completed,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sessionId,
                required int exerciseId,
                required int setNumber,
                Value<int?> reps = const Value.absent(),
                Value<double?> weightKg = const Value.absent(),
                Value<int?> holdSec = const Value.absent(),
                Value<bool> completed = const Value.absent(),
              }) => SessionSetsTableCompanion.insert(
                id: id,
                sessionId: sessionId,
                exerciseId: exerciseId,
                setNumber: setNumber,
                reps: reps,
                weightKg: weightKg,
                holdSec: holdSec,
                completed: completed,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionSetsTableTable, SessionSetsTableData>(
                    table,
                  ),
                  $$SessionSetsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false, exerciseId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sessionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.sessionId,
                                referencedTable:
                                    $$SessionSetsTableTableReferences
                                        ._sessionIdTable(db),
                                referencedColumn:
                                    $$SessionSetsTableTableReferences
                                        ._sessionIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (exerciseId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.exerciseId,
                                referencedTable:
                                    $$SessionSetsTableTableReferences
                                        ._exerciseIdTable(db),
                                referencedColumn:
                                    $$SessionSetsTableTableReferences
                                        ._exerciseIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SessionSetsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionSetsTableTable,
      SessionSetsTableData,
      $$SessionSetsTableTableFilterComposer,
      $$SessionSetsTableTableOrderingComposer,
      $$SessionSetsTableTableAnnotationComposer,
      $$SessionSetsTableTableCreateCompanionBuilder,
      $$SessionSetsTableTableUpdateCompanionBuilder,
      (SessionSetsTableData, $$SessionSetsTableTableReferences),
      SessionSetsTableData,
      PrefetchHooks Function({bool sessionId, bool exerciseId})
    >;
typedef $$StretchSequencesTableTableCreateCompanionBuilder =
    StretchSequencesTableCompanion Function({
      Value<int> id,
      required String name,
      Value<DateTime> createdAt,
    });
typedef $$StretchSequencesTableTableUpdateCompanionBuilder =
    StretchSequencesTableCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<DateTime> createdAt,
    });

final class $$StretchSequencesTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $StretchSequencesTableTable,
          StretchSequencesTableData
        > {
  $$StretchSequencesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $StretchSequenceItemsTableTable,
    List<StretchSequenceItemsTableData>
  >
  _stretchSequenceItemsTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.stretchSequenceItemsTable,
        aliasName: 'stretch_sequences__id__stretch_sequence_items__sequence_id',
      );

  $$StretchSequenceItemsTableTableProcessedTableManager
  get stretchSequenceItemsTableRefs {
    final manager = $$StretchSequenceItemsTableTableTableManager(
      $_db,
      $_db.stretchSequenceItemsTable,
    ).filter((f) => f.sequenceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _stretchSequenceItemsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$StretchSequencesTableTableFilterComposer
    extends Composer<_$AppDatabase, $StretchSequencesTableTable> {
  $$StretchSequencesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> stretchSequenceItemsTableRefs(
    Expression<bool> Function($$StretchSequenceItemsTableTableFilterComposer f)
    f,
  ) {
    final $$StretchSequenceItemsTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.stretchSequenceItemsTable,
          getReferencedColumn: (t) => t.sequenceId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$StretchSequenceItemsTableTableFilterComposer(
                $db: $db,
                $table: $db.stretchSequenceItemsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$StretchSequencesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $StretchSequencesTableTable> {
  $$StretchSequencesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StretchSequencesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $StretchSequencesTableTable> {
  $$StretchSequencesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> stretchSequenceItemsTableRefs<T extends Object>(
    Expression<T> Function($$StretchSequenceItemsTableTableAnnotationComposer a)
    f,
  ) {
    final $$StretchSequenceItemsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.stretchSequenceItemsTable,
          getReferencedColumn: (t) => t.sequenceId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$StretchSequenceItemsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.stretchSequenceItemsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$StretchSequencesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StretchSequencesTableTable,
          StretchSequencesTableData,
          $$StretchSequencesTableTableFilterComposer,
          $$StretchSequencesTableTableOrderingComposer,
          $$StretchSequencesTableTableAnnotationComposer,
          $$StretchSequencesTableTableCreateCompanionBuilder,
          $$StretchSequencesTableTableUpdateCompanionBuilder,
          (StretchSequencesTableData, $$StretchSequencesTableTableReferences),
          StretchSequencesTableData,
          PrefetchHooks Function({bool stretchSequenceItemsTableRefs})
        > {
  $$StretchSequencesTableTableTableManager(
    _$AppDatabase db,
    $StretchSequencesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StretchSequencesTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$StretchSequencesTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$StretchSequencesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => StretchSequencesTableCompanion(
                id: id,
                name: name,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<DateTime> createdAt = const Value.absent(),
              }) => StretchSequencesTableCompanion.insert(
                id: id,
                name: name,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $StretchSequencesTableTable,
                    StretchSequencesTableData
                  >(table),
                  $$StretchSequencesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({stretchSequenceItemsTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (stretchSequenceItemsTableRefs) db.stretchSequenceItemsTable,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (stretchSequenceItemsTableRefs)
                    await $_getPrefetchedDataByColumns<
                      StretchSequencesTableData,
                      $StretchSequencesTableTable,
                      StretchSequenceItemsTableData,
                      $StretchSequenceItemsTableTable
                    >(
                      currentTable: table,
                      referencedTable: $$StretchSequencesTableTableReferences
                          ._stretchSequenceItemsTableRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$StretchSequencesTableTableReferences(
                            db,
                            table,
                            p0,
                          ).stretchSequenceItemsTableRefs,
                      currentColumn: 'id',
                      referencedColumn: 'sequence_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$StretchSequencesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StretchSequencesTableTable,
      StretchSequencesTableData,
      $$StretchSequencesTableTableFilterComposer,
      $$StretchSequencesTableTableOrderingComposer,
      $$StretchSequencesTableTableAnnotationComposer,
      $$StretchSequencesTableTableCreateCompanionBuilder,
      $$StretchSequencesTableTableUpdateCompanionBuilder,
      (StretchSequencesTableData, $$StretchSequencesTableTableReferences),
      StretchSequencesTableData,
      PrefetchHooks Function({bool stretchSequenceItemsTableRefs})
    >;
typedef $$StretchSequenceItemsTableTableCreateCompanionBuilder =
    StretchSequenceItemsTableCompanion Function({
      Value<int> id,
      required int sequenceId,
      required String name,
      required int holdSec,
      required int sortOrder,
    });
typedef $$StretchSequenceItemsTableTableUpdateCompanionBuilder =
    StretchSequenceItemsTableCompanion Function({
      Value<int> id,
      Value<int> sequenceId,
      Value<String> name,
      Value<int> holdSec,
      Value<int> sortOrder,
    });

final class $$StretchSequenceItemsTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $StretchSequenceItemsTableTable,
          StretchSequenceItemsTableData
        > {
  $$StretchSequenceItemsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StretchSequencesTableTable _sequenceIdTable(_$AppDatabase db) =>
      db.stretchSequencesTable.createAlias(
        'stretch_sequence_items__sequence_id__stretch_sequences__id',
      );

  $$StretchSequencesTableTableProcessedTableManager get sequenceId {
    final $_column = $_itemColumn<int>('sequence_id')!;

    final manager = $$StretchSequencesTableTableTableManager(
      $_db,
      $_db.stretchSequencesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sequenceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StretchSequenceItemsTableTableFilterComposer
    extends Composer<_$AppDatabase, $StretchSequenceItemsTableTable> {
  $$StretchSequenceItemsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get holdSec => $composableBuilder(
    column: $table.holdSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$StretchSequencesTableTableFilterComposer get sequenceId {
    final $$StretchSequencesTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sequenceId,
          referencedTable: $db.stretchSequencesTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$StretchSequencesTableTableFilterComposer(
                $db: $db,
                $table: $db.stretchSequencesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$StretchSequenceItemsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $StretchSequenceItemsTableTable> {
  $$StretchSequenceItemsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get holdSec => $composableBuilder(
    column: $table.holdSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$StretchSequencesTableTableOrderingComposer get sequenceId {
    final $$StretchSequencesTableTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sequenceId,
          referencedTable: $db.stretchSequencesTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$StretchSequencesTableTableOrderingComposer(
                $db: $db,
                $table: $db.stretchSequencesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$StretchSequenceItemsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $StretchSequenceItemsTableTable> {
  $$StretchSequenceItemsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get holdSec =>
      $composableBuilder(column: $table.holdSec, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$StretchSequencesTableTableAnnotationComposer get sequenceId {
    final $$StretchSequencesTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sequenceId,
          referencedTable: $db.stretchSequencesTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$StretchSequencesTableTableAnnotationComposer(
                $db: $db,
                $table: $db.stretchSequencesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$StretchSequenceItemsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StretchSequenceItemsTableTable,
          StretchSequenceItemsTableData,
          $$StretchSequenceItemsTableTableFilterComposer,
          $$StretchSequenceItemsTableTableOrderingComposer,
          $$StretchSequenceItemsTableTableAnnotationComposer,
          $$StretchSequenceItemsTableTableCreateCompanionBuilder,
          $$StretchSequenceItemsTableTableUpdateCompanionBuilder,
          (
            StretchSequenceItemsTableData,
            $$StretchSequenceItemsTableTableReferences,
          ),
          StretchSequenceItemsTableData,
          PrefetchHooks Function({bool sequenceId})
        > {
  $$StretchSequenceItemsTableTableTableManager(
    _$AppDatabase db,
    $StretchSequenceItemsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StretchSequenceItemsTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$StretchSequenceItemsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$StretchSequenceItemsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sequenceId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> holdSec = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => StretchSequenceItemsTableCompanion(
                id: id,
                sequenceId: sequenceId,
                name: name,
                holdSec: holdSec,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sequenceId,
                required String name,
                required int holdSec,
                required int sortOrder,
              }) => StretchSequenceItemsTableCompanion.insert(
                id: id,
                sequenceId: sequenceId,
                name: name,
                holdSec: holdSec,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $StretchSequenceItemsTableTable,
                    StretchSequenceItemsTableData
                  >(table),
                  $$StretchSequenceItemsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sequenceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sequenceId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.sequenceId,
                                referencedTable:
                                    $$StretchSequenceItemsTableTableReferences
                                        ._sequenceIdTable(db),
                                referencedColumn:
                                    $$StretchSequenceItemsTableTableReferences
                                        ._sequenceIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$StretchSequenceItemsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StretchSequenceItemsTableTable,
      StretchSequenceItemsTableData,
      $$StretchSequenceItemsTableTableFilterComposer,
      $$StretchSequenceItemsTableTableOrderingComposer,
      $$StretchSequenceItemsTableTableAnnotationComposer,
      $$StretchSequenceItemsTableTableCreateCompanionBuilder,
      $$StretchSequenceItemsTableTableUpdateCompanionBuilder,
      (
        StretchSequenceItemsTableData,
        $$StretchSequenceItemsTableTableReferences,
      ),
      StretchSequenceItemsTableData,
      PrefetchHooks Function({bool sequenceId})
    >;
typedef $$AssessmentsTableTableCreateCompanionBuilder =
    AssessmentsTableCompanion Function({
      Value<int> id,
      required int level,
      required int rating,
      Value<bool> settled,
      Value<DateTime> completedAt,
    });
typedef $$AssessmentsTableTableUpdateCompanionBuilder =
    AssessmentsTableCompanion Function({
      Value<int> id,
      Value<int> level,
      Value<int> rating,
      Value<bool> settled,
      Value<DateTime> completedAt,
    });

class $$AssessmentsTableTableFilterComposer
    extends Composer<_$AppDatabase, $AssessmentsTableTable> {
  $$AssessmentsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get settled => $composableBuilder(
    column: $table.settled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AssessmentsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AssessmentsTableTable> {
  $$AssessmentsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get settled => $composableBuilder(
    column: $table.settled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AssessmentsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssessmentsTableTable> {
  $$AssessmentsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<int> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<bool> get settled =>
      $composableBuilder(column: $table.settled, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );
}

class $$AssessmentsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AssessmentsTableTable,
          AssessmentsTableData,
          $$AssessmentsTableTableFilterComposer,
          $$AssessmentsTableTableOrderingComposer,
          $$AssessmentsTableTableAnnotationComposer,
          $$AssessmentsTableTableCreateCompanionBuilder,
          $$AssessmentsTableTableUpdateCompanionBuilder,
          (
            AssessmentsTableData,
            BaseReferences<
              _$AppDatabase,
              $AssessmentsTableTable,
              AssessmentsTableData
            >,
          ),
          AssessmentsTableData,
          PrefetchHooks Function()
        > {
  $$AssessmentsTableTableTableManager(
    _$AppDatabase db,
    $AssessmentsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssessmentsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssessmentsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AssessmentsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> level = const Value.absent(),
                Value<int> rating = const Value.absent(),
                Value<bool> settled = const Value.absent(),
                Value<DateTime> completedAt = const Value.absent(),
              }) => AssessmentsTableCompanion(
                id: id,
                level: level,
                rating: rating,
                settled: settled,
                completedAt: completedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int level,
                required int rating,
                Value<bool> settled = const Value.absent(),
                Value<DateTime> completedAt = const Value.absent(),
              }) => AssessmentsTableCompanion.insert(
                id: id,
                level: level,
                rating: rating,
                settled: settled,
                completedAt: completedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AssessmentsTableTable, AssessmentsTableData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $AssessmentsTableTable,
                    AssessmentsTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AssessmentsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AssessmentsTableTable,
      AssessmentsTableData,
      $$AssessmentsTableTableFilterComposer,
      $$AssessmentsTableTableOrderingComposer,
      $$AssessmentsTableTableAnnotationComposer,
      $$AssessmentsTableTableCreateCompanionBuilder,
      $$AssessmentsTableTableUpdateCompanionBuilder,
      (
        AssessmentsTableData,
        BaseReferences<
          _$AppDatabase,
          $AssessmentsTableTable,
          AssessmentsTableData
        >,
      ),
      AssessmentsTableData,
      PrefetchHooks Function()
    >;
typedef $$PlanRunsTableTableCreateCompanionBuilder =
    PlanRunsTableCompanion Function({
      Value<int> id,
      required String planKey,
      Value<DateTime> startedAt,
      Value<DateTime?> endedAt,
      Value<String> mode,
    });
typedef $$PlanRunsTableTableUpdateCompanionBuilder =
    PlanRunsTableCompanion Function({
      Value<int> id,
      Value<String> planKey,
      Value<DateTime> startedAt,
      Value<DateTime?> endedAt,
      Value<String> mode,
    });

class $$PlanRunsTableTableFilterComposer
    extends Composer<_$AppDatabase, $PlanRunsTableTable> {
  $$PlanRunsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get planKey => $composableBuilder(
    column: $table.planKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlanRunsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $PlanRunsTableTable> {
  $$PlanRunsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get planKey => $composableBuilder(
    column: $table.planKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlanRunsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlanRunsTableTable> {
  $$PlanRunsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get planKey =>
      $composableBuilder(column: $table.planKey, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);
}

class $$PlanRunsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlanRunsTableTable,
          PlanRunsTableData,
          $$PlanRunsTableTableFilterComposer,
          $$PlanRunsTableTableOrderingComposer,
          $$PlanRunsTableTableAnnotationComposer,
          $$PlanRunsTableTableCreateCompanionBuilder,
          $$PlanRunsTableTableUpdateCompanionBuilder,
          (
            PlanRunsTableData,
            BaseReferences<
              _$AppDatabase,
              $PlanRunsTableTable,
              PlanRunsTableData
            >,
          ),
          PlanRunsTableData,
          PrefetchHooks Function()
        > {
  $$PlanRunsTableTableTableManager(_$AppDatabase db, $PlanRunsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanRunsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanRunsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlanRunsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> planKey = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<String> mode = const Value.absent(),
              }) => PlanRunsTableCompanion(
                id: id,
                planKey: planKey,
                startedAt: startedAt,
                endedAt: endedAt,
                mode: mode,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String planKey,
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<String> mode = const Value.absent(),
              }) => PlanRunsTableCompanion.insert(
                id: id,
                planKey: planKey,
                startedAt: startedAt,
                endedAt: endedAt,
                mode: mode,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlanRunsTableTable, PlanRunsTableData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PlanRunsTableTable,
                    PlanRunsTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlanRunsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlanRunsTableTable,
      PlanRunsTableData,
      $$PlanRunsTableTableFilterComposer,
      $$PlanRunsTableTableOrderingComposer,
      $$PlanRunsTableTableAnnotationComposer,
      $$PlanRunsTableTableCreateCompanionBuilder,
      $$PlanRunsTableTableUpdateCompanionBuilder,
      (
        PlanRunsTableData,
        BaseReferences<_$AppDatabase, $PlanRunsTableTable, PlanRunsTableData>,
      ),
      PlanRunsTableData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UserProfileTableTableTableManager get userProfileTable =>
      $$UserProfileTableTableTableManager(_db, _db.userProfileTable);
  $$ExercisesTableTableTableManager get exercisesTable =>
      $$ExercisesTableTableTableManager(_db, _db.exercisesTable);
  $$EquipmentTableTableTableManager get equipmentTable =>
      $$EquipmentTableTableTableManager(_db, _db.equipmentTable);
  $$PlacesTableTableTableManager get placesTable =>
      $$PlacesTableTableTableManager(_db, _db.placesTable);
  $$RoutinesTableTableTableManager get routinesTable =>
      $$RoutinesTableTableTableManager(_db, _db.routinesTable);
  $$RoutineExercisesTableTableTableManager get routineExercisesTable =>
      $$RoutineExercisesTableTableTableManager(_db, _db.routineExercisesTable);
  $$WorkoutSessionsTableTableTableManager get workoutSessionsTable =>
      $$WorkoutSessionsTableTableTableManager(_db, _db.workoutSessionsTable);
  $$SessionSetsTableTableTableManager get sessionSetsTable =>
      $$SessionSetsTableTableTableManager(_db, _db.sessionSetsTable);
  $$StretchSequencesTableTableTableManager get stretchSequencesTable =>
      $$StretchSequencesTableTableTableManager(_db, _db.stretchSequencesTable);
  $$StretchSequenceItemsTableTableTableManager get stretchSequenceItemsTable =>
      $$StretchSequenceItemsTableTableTableManager(
        _db,
        _db.stretchSequenceItemsTable,
      );
  $$AssessmentsTableTableTableManager get assessmentsTable =>
      $$AssessmentsTableTableTableManager(_db, _db.assessmentsTable);
  $$PlanRunsTableTableTableManager get planRunsTable =>
      $$PlanRunsTableTableTableManager(_db, _db.planRunsTable);
}
