// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ExpensesTable extends Expenses with TableInfo<$ExpensesTable, Expense> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpensesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receiptImagePathMeta = const VerificationMeta(
    'receiptImagePath',
  );
  @override
  late final GeneratedColumn<String> receiptImagePath = GeneratedColumn<String>(
    'receipt_image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    amount,
    categoryId,
    note,
    date,
    receiptImagePath,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expenses';
  @override
  VerificationContext validateIntegrity(
    Insertable<Expense> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('receipt_image_path')) {
      context.handle(
        _receiptImagePathMeta,
        receiptImagePath.isAcceptableOrUnknown(
          data['receipt_image_path']!,
          _receiptImagePathMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Expense map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Expense(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      receiptImagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}receipt_image_path'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ExpensesTable createAlias(String alias) {
    return $ExpensesTable(attachedDatabase, alias);
  }
}

class Expense extends DataClass implements Insertable<Expense> {
  final int id;
  final int amount;
  final String categoryId;
  final String note;
  final String date;
  final String? receiptImagePath;
  final DateTime createdAt;
  const Expense({
    required this.id,
    required this.amount,
    required this.categoryId,
    required this.note,
    required this.date,
    this.receiptImagePath,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['amount'] = Variable<int>(amount);
    map['category_id'] = Variable<String>(categoryId);
    map['note'] = Variable<String>(note);
    map['date'] = Variable<String>(date);
    if (!nullToAbsent || receiptImagePath != null) {
      map['receipt_image_path'] = Variable<String>(receiptImagePath);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ExpensesCompanion toCompanion(bool nullToAbsent) {
    return ExpensesCompanion(
      id: Value(id),
      amount: Value(amount),
      categoryId: Value(categoryId),
      note: Value(note),
      date: Value(date),
      receiptImagePath: receiptImagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(receiptImagePath),
      createdAt: Value(createdAt),
    );
  }

  factory Expense.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Expense(
      id: serializer.fromJson<int>(json['id']),
      amount: serializer.fromJson<int>(json['amount']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      note: serializer.fromJson<String>(json['note']),
      date: serializer.fromJson<String>(json['date']),
      receiptImagePath: serializer.fromJson<String?>(json['receiptImagePath']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'amount': serializer.toJson<int>(amount),
      'categoryId': serializer.toJson<String>(categoryId),
      'note': serializer.toJson<String>(note),
      'date': serializer.toJson<String>(date),
      'receiptImagePath': serializer.toJson<String?>(receiptImagePath),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Expense copyWith({
    int? id,
    int? amount,
    String? categoryId,
    String? note,
    String? date,
    Value<String?> receiptImagePath = const Value.absent(),
    DateTime? createdAt,
  }) => Expense(
    id: id ?? this.id,
    amount: amount ?? this.amount,
    categoryId: categoryId ?? this.categoryId,
    note: note ?? this.note,
    date: date ?? this.date,
    receiptImagePath: receiptImagePath.present
        ? receiptImagePath.value
        : this.receiptImagePath,
    createdAt: createdAt ?? this.createdAt,
  );
  Expense copyWithCompanion(ExpensesCompanion data) {
    return Expense(
      id: data.id.present ? data.id.value : this.id,
      amount: data.amount.present ? data.amount.value : this.amount,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      note: data.note.present ? data.note.value : this.note,
      date: data.date.present ? data.date.value : this.date,
      receiptImagePath: data.receiptImagePath.present
          ? data.receiptImagePath.value
          : this.receiptImagePath,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Expense(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('categoryId: $categoryId, ')
          ..write('note: $note, ')
          ..write('date: $date, ')
          ..write('receiptImagePath: $receiptImagePath, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    amount,
    categoryId,
    note,
    date,
    receiptImagePath,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Expense &&
          other.id == this.id &&
          other.amount == this.amount &&
          other.categoryId == this.categoryId &&
          other.note == this.note &&
          other.date == this.date &&
          other.receiptImagePath == this.receiptImagePath &&
          other.createdAt == this.createdAt);
}

class ExpensesCompanion extends UpdateCompanion<Expense> {
  final Value<int> id;
  final Value<int> amount;
  final Value<String> categoryId;
  final Value<String> note;
  final Value<String> date;
  final Value<String?> receiptImagePath;
  final Value<DateTime> createdAt;
  const ExpensesCompanion({
    this.id = const Value.absent(),
    this.amount = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.note = const Value.absent(),
    this.date = const Value.absent(),
    this.receiptImagePath = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ExpensesCompanion.insert({
    this.id = const Value.absent(),
    required int amount,
    required String categoryId,
    this.note = const Value.absent(),
    required String date,
    this.receiptImagePath = const Value.absent(),
    required DateTime createdAt,
  }) : amount = Value(amount),
       categoryId = Value(categoryId),
       date = Value(date),
       createdAt = Value(createdAt);
  static Insertable<Expense> custom({
    Expression<int>? id,
    Expression<int>? amount,
    Expression<String>? categoryId,
    Expression<String>? note,
    Expression<String>? date,
    Expression<String>? receiptImagePath,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (amount != null) 'amount': amount,
      if (categoryId != null) 'category_id': categoryId,
      if (note != null) 'note': note,
      if (date != null) 'date': date,
      if (receiptImagePath != null) 'receipt_image_path': receiptImagePath,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ExpensesCompanion copyWith({
    Value<int>? id,
    Value<int>? amount,
    Value<String>? categoryId,
    Value<String>? note,
    Value<String>? date,
    Value<String?>? receiptImagePath,
    Value<DateTime>? createdAt,
  }) {
    return ExpensesCompanion(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      note: note ?? this.note,
      date: date ?? this.date,
      receiptImagePath: receiptImagePath ?? this.receiptImagePath,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (receiptImagePath.present) {
      map['receipt_image_path'] = Variable<String>(receiptImagePath.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpensesCompanion(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('categoryId: $categoryId, ')
          ..write('note: $note, ')
          ..write('date: $date, ')
          ..write('receiptImagePath: $receiptImagePath, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $RemindersTable extends Reminders
    with TableInfo<$RemindersTable, Reminder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RemindersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduledAtMeta = const VerificationMeta(
    'scheduledAt',
  );
  @override
  late final GeneratedColumn<DateTime> scheduledAt = GeneratedColumn<DateTime>(
    'date_time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repeatTypeMeta = const VerificationMeta(
    'repeatType',
  );
  @override
  late final GeneratedColumn<String> repeatType = GeneratedColumn<String>(
    'repeat_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('none'),
  );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _isSpecialDayMeta = const VerificationMeta(
    'isSpecialDay',
  );
  @override
  late final GeneratedColumn<bool> isSpecialDay = GeneratedColumn<bool>(
    'is_special_day',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_special_day" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _specialTypeMeta = const VerificationMeta(
    'specialType',
  );
  @override
  late final GeneratedColumn<String> specialType = GeneratedColumn<String>(
    'special_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    scheduledAt,
    repeatType,
    isEnabled,
    isSpecialDay,
    specialType,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminders';
  @override
  VerificationContext validateIntegrity(
    Insertable<Reminder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('date_time')) {
      context.handle(
        _scheduledAtMeta,
        scheduledAt.isAcceptableOrUnknown(data['date_time']!, _scheduledAtMeta),
      );
    } else if (isInserting) {
      context.missing(_scheduledAtMeta);
    }
    if (data.containsKey('repeat_type')) {
      context.handle(
        _repeatTypeMeta,
        repeatType.isAcceptableOrUnknown(data['repeat_type']!, _repeatTypeMeta),
      );
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    if (data.containsKey('is_special_day')) {
      context.handle(
        _isSpecialDayMeta,
        isSpecialDay.isAcceptableOrUnknown(
          data['is_special_day']!,
          _isSpecialDayMeta,
        ),
      );
    }
    if (data.containsKey('special_type')) {
      context.handle(
        _specialTypeMeta,
        specialType.isAcceptableOrUnknown(
          data['special_type']!,
          _specialTypeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Reminder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Reminder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      scheduledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_time'],
      )!,
      repeatType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repeat_type'],
      )!,
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
      isSpecialDay: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_special_day'],
      )!,
      specialType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}special_type'],
      ),
    );
  }

  @override
  $RemindersTable createAlias(String alias) {
    return $RemindersTable(attachedDatabase, alias);
  }
}

class Reminder extends DataClass implements Insertable<Reminder> {
  final int id;
  final String title;
  final DateTime scheduledAt;
  final String repeatType;
  final bool isEnabled;
  final bool isSpecialDay;
  final String? specialType;
  const Reminder({
    required this.id,
    required this.title,
    required this.scheduledAt,
    required this.repeatType,
    required this.isEnabled,
    required this.isSpecialDay,
    this.specialType,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['date_time'] = Variable<DateTime>(scheduledAt);
    map['repeat_type'] = Variable<String>(repeatType);
    map['is_enabled'] = Variable<bool>(isEnabled);
    map['is_special_day'] = Variable<bool>(isSpecialDay);
    if (!nullToAbsent || specialType != null) {
      map['special_type'] = Variable<String>(specialType);
    }
    return map;
  }

  RemindersCompanion toCompanion(bool nullToAbsent) {
    return RemindersCompanion(
      id: Value(id),
      title: Value(title),
      scheduledAt: Value(scheduledAt),
      repeatType: Value(repeatType),
      isEnabled: Value(isEnabled),
      isSpecialDay: Value(isSpecialDay),
      specialType: specialType == null && nullToAbsent
          ? const Value.absent()
          : Value(specialType),
    );
  }

  factory Reminder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Reminder(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      scheduledAt: serializer.fromJson<DateTime>(json['scheduledAt']),
      repeatType: serializer.fromJson<String>(json['repeatType']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
      isSpecialDay: serializer.fromJson<bool>(json['isSpecialDay']),
      specialType: serializer.fromJson<String?>(json['specialType']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'scheduledAt': serializer.toJson<DateTime>(scheduledAt),
      'repeatType': serializer.toJson<String>(repeatType),
      'isEnabled': serializer.toJson<bool>(isEnabled),
      'isSpecialDay': serializer.toJson<bool>(isSpecialDay),
      'specialType': serializer.toJson<String?>(specialType),
    };
  }

  Reminder copyWith({
    int? id,
    String? title,
    DateTime? scheduledAt,
    String? repeatType,
    bool? isEnabled,
    bool? isSpecialDay,
    Value<String?> specialType = const Value.absent(),
  }) => Reminder(
    id: id ?? this.id,
    title: title ?? this.title,
    scheduledAt: scheduledAt ?? this.scheduledAt,
    repeatType: repeatType ?? this.repeatType,
    isEnabled: isEnabled ?? this.isEnabled,
    isSpecialDay: isSpecialDay ?? this.isSpecialDay,
    specialType: specialType.present ? specialType.value : this.specialType,
  );
  Reminder copyWithCompanion(RemindersCompanion data) {
    return Reminder(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      scheduledAt: data.scheduledAt.present
          ? data.scheduledAt.value
          : this.scheduledAt,
      repeatType: data.repeatType.present
          ? data.repeatType.value
          : this.repeatType,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
      isSpecialDay: data.isSpecialDay.present
          ? data.isSpecialDay.value
          : this.isSpecialDay,
      specialType: data.specialType.present
          ? data.specialType.value
          : this.specialType,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Reminder(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('repeatType: $repeatType, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('isSpecialDay: $isSpecialDay, ')
          ..write('specialType: $specialType')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    scheduledAt,
    repeatType,
    isEnabled,
    isSpecialDay,
    specialType,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Reminder &&
          other.id == this.id &&
          other.title == this.title &&
          other.scheduledAt == this.scheduledAt &&
          other.repeatType == this.repeatType &&
          other.isEnabled == this.isEnabled &&
          other.isSpecialDay == this.isSpecialDay &&
          other.specialType == this.specialType);
}

class RemindersCompanion extends UpdateCompanion<Reminder> {
  final Value<int> id;
  final Value<String> title;
  final Value<DateTime> scheduledAt;
  final Value<String> repeatType;
  final Value<bool> isEnabled;
  final Value<bool> isSpecialDay;
  final Value<String?> specialType;
  const RemindersCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.scheduledAt = const Value.absent(),
    this.repeatType = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.isSpecialDay = const Value.absent(),
    this.specialType = const Value.absent(),
  });
  RemindersCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required DateTime scheduledAt,
    this.repeatType = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.isSpecialDay = const Value.absent(),
    this.specialType = const Value.absent(),
  }) : title = Value(title),
       scheduledAt = Value(scheduledAt);
  static Insertable<Reminder> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<DateTime>? scheduledAt,
    Expression<String>? repeatType,
    Expression<bool>? isEnabled,
    Expression<bool>? isSpecialDay,
    Expression<String>? specialType,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (scheduledAt != null) 'date_time': scheduledAt,
      if (repeatType != null) 'repeat_type': repeatType,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (isSpecialDay != null) 'is_special_day': isSpecialDay,
      if (specialType != null) 'special_type': specialType,
    });
  }

  RemindersCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<DateTime>? scheduledAt,
    Value<String>? repeatType,
    Value<bool>? isEnabled,
    Value<bool>? isSpecialDay,
    Value<String?>? specialType,
  }) {
    return RemindersCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      repeatType: repeatType ?? this.repeatType,
      isEnabled: isEnabled ?? this.isEnabled,
      isSpecialDay: isSpecialDay ?? this.isSpecialDay,
      specialType: specialType ?? this.specialType,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (scheduledAt.present) {
      map['date_time'] = Variable<DateTime>(scheduledAt.value);
    }
    if (repeatType.present) {
      map['repeat_type'] = Variable<String>(repeatType.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    if (isSpecialDay.present) {
      map['is_special_day'] = Variable<bool>(isSpecialDay.value);
    }
    if (specialType.present) {
      map['special_type'] = Variable<String>(specialType.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RemindersCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('repeatType: $repeatType, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('isSpecialDay: $isSpecialDay, ')
          ..write('specialType: $specialType')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _dailyBudgetLimitMeta = const VerificationMeta(
    'dailyBudgetLimit',
  );
  @override
  late final GeneratedColumn<int> dailyBudgetLimit = GeneratedColumn<int>(
    'daily_budget_limit',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(200000),
  );
  static const VerificationMeta _monthlyBudgetLimitMeta =
      const VerificationMeta('monthlyBudgetLimit');
  @override
  late final GeneratedColumn<int> monthlyBudgetLimit = GeneratedColumn<int>(
    'monthly_budget_limit',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(5000000),
  );
  static const VerificationMeta _dailyReminderEnabledMeta =
      const VerificationMeta('dailyReminderEnabled');
  @override
  late final GeneratedColumn<bool> dailyReminderEnabled = GeneratedColumn<bool>(
    'daily_reminder_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("daily_reminder_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _dailyReminderHourMeta = const VerificationMeta(
    'dailyReminderHour',
  );
  @override
  late final GeneratedColumn<int> dailyReminderHour = GeneratedColumn<int>(
    'daily_reminder_hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(19),
  );
  static const VerificationMeta _dailyReminderMinuteMeta =
      const VerificationMeta('dailyReminderMinute');
  @override
  late final GeneratedColumn<int> dailyReminderMinute = GeneratedColumn<int>(
    'daily_reminder_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastOpenedDateMeta = const VerificationMeta(
    'lastOpenedDate',
  );
  @override
  late final GeneratedColumn<String> lastOpenedDate = GeneratedColumn<String>(
    'last_opened_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _hasTippedSupporterMeta =
      const VerificationMeta('hasTippedSupporter');
  @override
  late final GeneratedColumn<bool> hasTippedSupporter = GeneratedColumn<bool>(
    'has_tipped_supporter',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_tipped_supporter" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _zodiacIdMeta = const VerificationMeta(
    'zodiacId',
  );
  @override
  late final GeneratedColumn<String> zodiacId = GeneratedColumn<String>(
    'zodiac_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('dog'),
  );
  static const VerificationMeta _bookNameMeta = const VerificationMeta(
    'bookName',
  );
  @override
  late final GeneratedColumn<String> bookName = GeneratedColumn<String>(
    'book_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localeCodeMeta = const VerificationMeta(
    'localeCode',
  );
  @override
  late final GeneratedColumn<String> localeCode = GeneratedColumn<String>(
    'locale_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('vi'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dailyBudgetLimit,
    monthlyBudgetLimit,
    dailyReminderEnabled,
    dailyReminderHour,
    dailyReminderMinute,
    lastOpenedDate,
    hasTippedSupporter,
    zodiacId,
    bookName,
    localeCode,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('daily_budget_limit')) {
      context.handle(
        _dailyBudgetLimitMeta,
        dailyBudgetLimit.isAcceptableOrUnknown(
          data['daily_budget_limit']!,
          _dailyBudgetLimitMeta,
        ),
      );
    }
    if (data.containsKey('monthly_budget_limit')) {
      context.handle(
        _monthlyBudgetLimitMeta,
        monthlyBudgetLimit.isAcceptableOrUnknown(
          data['monthly_budget_limit']!,
          _monthlyBudgetLimitMeta,
        ),
      );
    }
    if (data.containsKey('daily_reminder_enabled')) {
      context.handle(
        _dailyReminderEnabledMeta,
        dailyReminderEnabled.isAcceptableOrUnknown(
          data['daily_reminder_enabled']!,
          _dailyReminderEnabledMeta,
        ),
      );
    }
    if (data.containsKey('daily_reminder_hour')) {
      context.handle(
        _dailyReminderHourMeta,
        dailyReminderHour.isAcceptableOrUnknown(
          data['daily_reminder_hour']!,
          _dailyReminderHourMeta,
        ),
      );
    }
    if (data.containsKey('daily_reminder_minute')) {
      context.handle(
        _dailyReminderMinuteMeta,
        dailyReminderMinute.isAcceptableOrUnknown(
          data['daily_reminder_minute']!,
          _dailyReminderMinuteMeta,
        ),
      );
    }
    if (data.containsKey('last_opened_date')) {
      context.handle(
        _lastOpenedDateMeta,
        lastOpenedDate.isAcceptableOrUnknown(
          data['last_opened_date']!,
          _lastOpenedDateMeta,
        ),
      );
    }
    if (data.containsKey('has_tipped_supporter')) {
      context.handle(
        _hasTippedSupporterMeta,
        hasTippedSupporter.isAcceptableOrUnknown(
          data['has_tipped_supporter']!,
          _hasTippedSupporterMeta,
        ),
      );
    }
    if (data.containsKey('zodiac_id')) {
      context.handle(
        _zodiacIdMeta,
        zodiacId.isAcceptableOrUnknown(data['zodiac_id']!, _zodiacIdMeta),
      );
    }
    if (data.containsKey('book_name')) {
      context.handle(
        _bookNameMeta,
        bookName.isAcceptableOrUnknown(data['book_name']!, _bookNameMeta),
      );
    }
    if (data.containsKey('locale_code')) {
      context.handle(
        _localeCodeMeta,
        localeCode.isAcceptableOrUnknown(data['locale_code']!, _localeCodeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      dailyBudgetLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_budget_limit'],
      )!,
      monthlyBudgetLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_budget_limit'],
      )!,
      dailyReminderEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}daily_reminder_enabled'],
      )!,
      dailyReminderHour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_reminder_hour'],
      )!,
      dailyReminderMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_reminder_minute'],
      )!,
      lastOpenedDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_opened_date'],
      )!,
      hasTippedSupporter: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_tipped_supporter'],
      )!,
      zodiacId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}zodiac_id'],
      )!,
      bookName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_name'],
      ),
      localeCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locale_code'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final int id;
  final int dailyBudgetLimit;
  final int monthlyBudgetLimit;
  final bool dailyReminderEnabled;
  final int dailyReminderHour;
  final int dailyReminderMinute;
  final String lastOpenedDate;
  final bool hasTippedSupporter;
  final String zodiacId;
  final String? bookName;
  final String localeCode;
  const AppSetting({
    required this.id,
    required this.dailyBudgetLimit,
    required this.monthlyBudgetLimit,
    required this.dailyReminderEnabled,
    required this.dailyReminderHour,
    required this.dailyReminderMinute,
    required this.lastOpenedDate,
    required this.hasTippedSupporter,
    required this.zodiacId,
    this.bookName,
    required this.localeCode,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['daily_budget_limit'] = Variable<int>(dailyBudgetLimit);
    map['monthly_budget_limit'] = Variable<int>(monthlyBudgetLimit);
    map['daily_reminder_enabled'] = Variable<bool>(dailyReminderEnabled);
    map['daily_reminder_hour'] = Variable<int>(dailyReminderHour);
    map['daily_reminder_minute'] = Variable<int>(dailyReminderMinute);
    map['last_opened_date'] = Variable<String>(lastOpenedDate);
    map['has_tipped_supporter'] = Variable<bool>(hasTippedSupporter);
    map['zodiac_id'] = Variable<String>(zodiacId);
    if (!nullToAbsent || bookName != null) {
      map['book_name'] = Variable<String>(bookName);
    }
    map['locale_code'] = Variable<String>(localeCode);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      id: Value(id),
      dailyBudgetLimit: Value(dailyBudgetLimit),
      monthlyBudgetLimit: Value(monthlyBudgetLimit),
      dailyReminderEnabled: Value(dailyReminderEnabled),
      dailyReminderHour: Value(dailyReminderHour),
      dailyReminderMinute: Value(dailyReminderMinute),
      lastOpenedDate: Value(lastOpenedDate),
      hasTippedSupporter: Value(hasTippedSupporter),
      zodiacId: Value(zodiacId),
      bookName: bookName == null && nullToAbsent
          ? const Value.absent()
          : Value(bookName),
      localeCode: Value(localeCode),
    );
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      id: serializer.fromJson<int>(json['id']),
      dailyBudgetLimit: serializer.fromJson<int>(json['dailyBudgetLimit']),
      monthlyBudgetLimit: serializer.fromJson<int>(json['monthlyBudgetLimit']),
      dailyReminderEnabled: serializer.fromJson<bool>(
        json['dailyReminderEnabled'],
      ),
      dailyReminderHour: serializer.fromJson<int>(json['dailyReminderHour']),
      dailyReminderMinute: serializer.fromJson<int>(
        json['dailyReminderMinute'],
      ),
      lastOpenedDate: serializer.fromJson<String>(json['lastOpenedDate']),
      hasTippedSupporter: serializer.fromJson<bool>(json['hasTippedSupporter']),
      zodiacId: serializer.fromJson<String>(json['zodiacId']),
      bookName: serializer.fromJson<String?>(json['bookName']),
      localeCode: serializer.fromJson<String>(json['localeCode']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dailyBudgetLimit': serializer.toJson<int>(dailyBudgetLimit),
      'monthlyBudgetLimit': serializer.toJson<int>(monthlyBudgetLimit),
      'dailyReminderEnabled': serializer.toJson<bool>(dailyReminderEnabled),
      'dailyReminderHour': serializer.toJson<int>(dailyReminderHour),
      'dailyReminderMinute': serializer.toJson<int>(dailyReminderMinute),
      'lastOpenedDate': serializer.toJson<String>(lastOpenedDate),
      'hasTippedSupporter': serializer.toJson<bool>(hasTippedSupporter),
      'zodiacId': serializer.toJson<String>(zodiacId),
      'bookName': serializer.toJson<String?>(bookName),
      'localeCode': serializer.toJson<String>(localeCode),
    };
  }

  AppSetting copyWith({
    int? id,
    int? dailyBudgetLimit,
    int? monthlyBudgetLimit,
    bool? dailyReminderEnabled,
    int? dailyReminderHour,
    int? dailyReminderMinute,
    String? lastOpenedDate,
    bool? hasTippedSupporter,
    String? zodiacId,
    Value<String?> bookName = const Value.absent(),
    String? localeCode,
  }) => AppSetting(
    id: id ?? this.id,
    dailyBudgetLimit: dailyBudgetLimit ?? this.dailyBudgetLimit,
    monthlyBudgetLimit: monthlyBudgetLimit ?? this.monthlyBudgetLimit,
    dailyReminderEnabled: dailyReminderEnabled ?? this.dailyReminderEnabled,
    dailyReminderHour: dailyReminderHour ?? this.dailyReminderHour,
    dailyReminderMinute: dailyReminderMinute ?? this.dailyReminderMinute,
    lastOpenedDate: lastOpenedDate ?? this.lastOpenedDate,
    hasTippedSupporter: hasTippedSupporter ?? this.hasTippedSupporter,
    zodiacId: zodiacId ?? this.zodiacId,
    bookName: bookName.present ? bookName.value : this.bookName,
    localeCode: localeCode ?? this.localeCode,
  );
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      id: data.id.present ? data.id.value : this.id,
      dailyBudgetLimit: data.dailyBudgetLimit.present
          ? data.dailyBudgetLimit.value
          : this.dailyBudgetLimit,
      monthlyBudgetLimit: data.monthlyBudgetLimit.present
          ? data.monthlyBudgetLimit.value
          : this.monthlyBudgetLimit,
      dailyReminderEnabled: data.dailyReminderEnabled.present
          ? data.dailyReminderEnabled.value
          : this.dailyReminderEnabled,
      dailyReminderHour: data.dailyReminderHour.present
          ? data.dailyReminderHour.value
          : this.dailyReminderHour,
      dailyReminderMinute: data.dailyReminderMinute.present
          ? data.dailyReminderMinute.value
          : this.dailyReminderMinute,
      lastOpenedDate: data.lastOpenedDate.present
          ? data.lastOpenedDate.value
          : this.lastOpenedDate,
      hasTippedSupporter: data.hasTippedSupporter.present
          ? data.hasTippedSupporter.value
          : this.hasTippedSupporter,
      zodiacId: data.zodiacId.present ? data.zodiacId.value : this.zodiacId,
      bookName: data.bookName.present ? data.bookName.value : this.bookName,
      localeCode: data.localeCode.present
          ? data.localeCode.value
          : this.localeCode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('id: $id, ')
          ..write('dailyBudgetLimit: $dailyBudgetLimit, ')
          ..write('monthlyBudgetLimit: $monthlyBudgetLimit, ')
          ..write('dailyReminderEnabled: $dailyReminderEnabled, ')
          ..write('dailyReminderHour: $dailyReminderHour, ')
          ..write('dailyReminderMinute: $dailyReminderMinute, ')
          ..write('lastOpenedDate: $lastOpenedDate, ')
          ..write('hasTippedSupporter: $hasTippedSupporter, ')
          ..write('zodiacId: $zodiacId, ')
          ..write('bookName: $bookName, ')
          ..write('localeCode: $localeCode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dailyBudgetLimit,
    monthlyBudgetLimit,
    dailyReminderEnabled,
    dailyReminderHour,
    dailyReminderMinute,
    lastOpenedDate,
    hasTippedSupporter,
    zodiacId,
    bookName,
    localeCode,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.id == this.id &&
          other.dailyBudgetLimit == this.dailyBudgetLimit &&
          other.monthlyBudgetLimit == this.monthlyBudgetLimit &&
          other.dailyReminderEnabled == this.dailyReminderEnabled &&
          other.dailyReminderHour == this.dailyReminderHour &&
          other.dailyReminderMinute == this.dailyReminderMinute &&
          other.lastOpenedDate == this.lastOpenedDate &&
          other.hasTippedSupporter == this.hasTippedSupporter &&
          other.zodiacId == this.zodiacId &&
          other.bookName == this.bookName &&
          other.localeCode == this.localeCode);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<int> id;
  final Value<int> dailyBudgetLimit;
  final Value<int> monthlyBudgetLimit;
  final Value<bool> dailyReminderEnabled;
  final Value<int> dailyReminderHour;
  final Value<int> dailyReminderMinute;
  final Value<String> lastOpenedDate;
  final Value<bool> hasTippedSupporter;
  final Value<String> zodiacId;
  final Value<String?> bookName;
  final Value<String> localeCode;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.dailyBudgetLimit = const Value.absent(),
    this.monthlyBudgetLimit = const Value.absent(),
    this.dailyReminderEnabled = const Value.absent(),
    this.dailyReminderHour = const Value.absent(),
    this.dailyReminderMinute = const Value.absent(),
    this.lastOpenedDate = const Value.absent(),
    this.hasTippedSupporter = const Value.absent(),
    this.zodiacId = const Value.absent(),
    this.bookName = const Value.absent(),
    this.localeCode = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.dailyBudgetLimit = const Value.absent(),
    this.monthlyBudgetLimit = const Value.absent(),
    this.dailyReminderEnabled = const Value.absent(),
    this.dailyReminderHour = const Value.absent(),
    this.dailyReminderMinute = const Value.absent(),
    this.lastOpenedDate = const Value.absent(),
    this.hasTippedSupporter = const Value.absent(),
    this.zodiacId = const Value.absent(),
    this.bookName = const Value.absent(),
    this.localeCode = const Value.absent(),
  });
  static Insertable<AppSetting> custom({
    Expression<int>? id,
    Expression<int>? dailyBudgetLimit,
    Expression<int>? monthlyBudgetLimit,
    Expression<bool>? dailyReminderEnabled,
    Expression<int>? dailyReminderHour,
    Expression<int>? dailyReminderMinute,
    Expression<String>? lastOpenedDate,
    Expression<bool>? hasTippedSupporter,
    Expression<String>? zodiacId,
    Expression<String>? bookName,
    Expression<String>? localeCode,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dailyBudgetLimit != null) 'daily_budget_limit': dailyBudgetLimit,
      if (monthlyBudgetLimit != null)
        'monthly_budget_limit': monthlyBudgetLimit,
      if (dailyReminderEnabled != null)
        'daily_reminder_enabled': dailyReminderEnabled,
      if (dailyReminderHour != null) 'daily_reminder_hour': dailyReminderHour,
      if (dailyReminderMinute != null)
        'daily_reminder_minute': dailyReminderMinute,
      if (lastOpenedDate != null) 'last_opened_date': lastOpenedDate,
      if (hasTippedSupporter != null)
        'has_tipped_supporter': hasTippedSupporter,
      if (zodiacId != null) 'zodiac_id': zodiacId,
      if (bookName != null) 'book_name': bookName,
      if (localeCode != null) 'locale_code': localeCode,
    });
  }

  AppSettingsCompanion copyWith({
    Value<int>? id,
    Value<int>? dailyBudgetLimit,
    Value<int>? monthlyBudgetLimit,
    Value<bool>? dailyReminderEnabled,
    Value<int>? dailyReminderHour,
    Value<int>? dailyReminderMinute,
    Value<String>? lastOpenedDate,
    Value<bool>? hasTippedSupporter,
    Value<String>? zodiacId,
    Value<String?>? bookName,
    Value<String>? localeCode,
  }) {
    return AppSettingsCompanion(
      id: id ?? this.id,
      dailyBudgetLimit: dailyBudgetLimit ?? this.dailyBudgetLimit,
      monthlyBudgetLimit: monthlyBudgetLimit ?? this.monthlyBudgetLimit,
      dailyReminderEnabled: dailyReminderEnabled ?? this.dailyReminderEnabled,
      dailyReminderHour: dailyReminderHour ?? this.dailyReminderHour,
      dailyReminderMinute: dailyReminderMinute ?? this.dailyReminderMinute,
      lastOpenedDate: lastOpenedDate ?? this.lastOpenedDate,
      hasTippedSupporter: hasTippedSupporter ?? this.hasTippedSupporter,
      zodiacId: zodiacId ?? this.zodiacId,
      bookName: bookName ?? this.bookName,
      localeCode: localeCode ?? this.localeCode,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dailyBudgetLimit.present) {
      map['daily_budget_limit'] = Variable<int>(dailyBudgetLimit.value);
    }
    if (monthlyBudgetLimit.present) {
      map['monthly_budget_limit'] = Variable<int>(monthlyBudgetLimit.value);
    }
    if (dailyReminderEnabled.present) {
      map['daily_reminder_enabled'] = Variable<bool>(
        dailyReminderEnabled.value,
      );
    }
    if (dailyReminderHour.present) {
      map['daily_reminder_hour'] = Variable<int>(dailyReminderHour.value);
    }
    if (dailyReminderMinute.present) {
      map['daily_reminder_minute'] = Variable<int>(dailyReminderMinute.value);
    }
    if (lastOpenedDate.present) {
      map['last_opened_date'] = Variable<String>(lastOpenedDate.value);
    }
    if (hasTippedSupporter.present) {
      map['has_tipped_supporter'] = Variable<bool>(hasTippedSupporter.value);
    }
    if (zodiacId.present) {
      map['zodiac_id'] = Variable<String>(zodiacId.value);
    }
    if (bookName.present) {
      map['book_name'] = Variable<String>(bookName.value);
    }
    if (localeCode.present) {
      map['locale_code'] = Variable<String>(localeCode.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('id: $id, ')
          ..write('dailyBudgetLimit: $dailyBudgetLimit, ')
          ..write('monthlyBudgetLimit: $monthlyBudgetLimit, ')
          ..write('dailyReminderEnabled: $dailyReminderEnabled, ')
          ..write('dailyReminderHour: $dailyReminderHour, ')
          ..write('dailyReminderMinute: $dailyReminderMinute, ')
          ..write('lastOpenedDate: $lastOpenedDate, ')
          ..write('hasTippedSupporter: $hasTippedSupporter, ')
          ..write('zodiacId: $zodiacId, ')
          ..write('bookName: $bookName, ')
          ..write('localeCode: $localeCode')
          ..write(')'))
        .toString();
  }
}

abstract class _$SoCunDatabase extends GeneratedDatabase {
  _$SoCunDatabase(QueryExecutor e) : super(e);
  $SoCunDatabaseManager get managers => $SoCunDatabaseManager(this);
  late final $ExpensesTable expenses = $ExpensesTable(this);
  late final $RemindersTable reminders = $RemindersTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    expenses,
    reminders,
    appSettings,
  ];
}

typedef $$ExpensesTableCreateCompanionBuilder =
    ExpensesCompanion Function({
      Value<int> id,
      required int amount,
      required String categoryId,
      Value<String> note,
      required String date,
      Value<String?> receiptImagePath,
      required DateTime createdAt,
    });
typedef $$ExpensesTableUpdateCompanionBuilder =
    ExpensesCompanion Function({
      Value<int> id,
      Value<int> amount,
      Value<String> categoryId,
      Value<String> note,
      Value<String> date,
      Value<String?> receiptImagePath,
      Value<DateTime> createdAt,
    });

class $$ExpensesTableFilterComposer
    extends Composer<_$SoCunDatabase, $ExpensesTable> {
  $$ExpensesTableFilterComposer({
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

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get receiptImagePath => $composableBuilder(
    column: $table.receiptImagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExpensesTableOrderingComposer
    extends Composer<_$SoCunDatabase, $ExpensesTable> {
  $$ExpensesTableOrderingComposer({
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

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get receiptImagePath => $composableBuilder(
    column: $table.receiptImagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExpensesTableAnnotationComposer
    extends Composer<_$SoCunDatabase, $ExpensesTable> {
  $$ExpensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get receiptImagePath => $composableBuilder(
    column: $table.receiptImagePath,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ExpensesTableTableManager
    extends
        RootTableManager<
          _$SoCunDatabase,
          $ExpensesTable,
          Expense,
          $$ExpensesTableFilterComposer,
          $$ExpensesTableOrderingComposer,
          $$ExpensesTableAnnotationComposer,
          $$ExpensesTableCreateCompanionBuilder,
          $$ExpensesTableUpdateCompanionBuilder,
          (Expense, BaseReferences<_$SoCunDatabase, $ExpensesTable, Expense>),
          Expense,
          PrefetchHooks Function()
        > {
  $$ExpensesTableTableManager(_$SoCunDatabase db, $ExpensesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String?> receiptImagePath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ExpensesCompanion(
                id: id,
                amount: amount,
                categoryId: categoryId,
                note: note,
                date: date,
                receiptImagePath: receiptImagePath,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int amount,
                required String categoryId,
                Value<String> note = const Value.absent(),
                required String date,
                Value<String?> receiptImagePath = const Value.absent(),
                required DateTime createdAt,
              }) => ExpensesCompanion.insert(
                id: id,
                amount: amount,
                categoryId: categoryId,
                note: note,
                date: date,
                receiptImagePath: receiptImagePath,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExpensesTable, Expense>(table),
                  BaseReferences<_$SoCunDatabase, $ExpensesTable, Expense>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExpensesTableProcessedTableManager =
    ProcessedTableManager<
      _$SoCunDatabase,
      $ExpensesTable,
      Expense,
      $$ExpensesTableFilterComposer,
      $$ExpensesTableOrderingComposer,
      $$ExpensesTableAnnotationComposer,
      $$ExpensesTableCreateCompanionBuilder,
      $$ExpensesTableUpdateCompanionBuilder,
      (Expense, BaseReferences<_$SoCunDatabase, $ExpensesTable, Expense>),
      Expense,
      PrefetchHooks Function()
    >;
typedef $$RemindersTableCreateCompanionBuilder =
    RemindersCompanion Function({
      Value<int> id,
      required String title,
      required DateTime scheduledAt,
      Value<String> repeatType,
      Value<bool> isEnabled,
      Value<bool> isSpecialDay,
      Value<String?> specialType,
    });
typedef $$RemindersTableUpdateCompanionBuilder =
    RemindersCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<DateTime> scheduledAt,
      Value<String> repeatType,
      Value<bool> isEnabled,
      Value<bool> isSpecialDay,
      Value<String?> specialType,
    });

class $$RemindersTableFilterComposer
    extends Composer<_$SoCunDatabase, $RemindersTable> {
  $$RemindersTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repeatType => $composableBuilder(
    column: $table.repeatType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSpecialDay => $composableBuilder(
    column: $table.isSpecialDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get specialType => $composableBuilder(
    column: $table.specialType,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RemindersTableOrderingComposer
    extends Composer<_$SoCunDatabase, $RemindersTable> {
  $$RemindersTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repeatType => $composableBuilder(
    column: $table.repeatType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSpecialDay => $composableBuilder(
    column: $table.isSpecialDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get specialType => $composableBuilder(
    column: $table.specialType,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RemindersTableAnnotationComposer
    extends Composer<_$SoCunDatabase, $RemindersTable> {
  $$RemindersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get repeatType => $composableBuilder(
    column: $table.repeatType,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  GeneratedColumn<bool> get isSpecialDay => $composableBuilder(
    column: $table.isSpecialDay,
    builder: (column) => column,
  );

  GeneratedColumn<String> get specialType => $composableBuilder(
    column: $table.specialType,
    builder: (column) => column,
  );
}

class $$RemindersTableTableManager
    extends
        RootTableManager<
          _$SoCunDatabase,
          $RemindersTable,
          Reminder,
          $$RemindersTableFilterComposer,
          $$RemindersTableOrderingComposer,
          $$RemindersTableAnnotationComposer,
          $$RemindersTableCreateCompanionBuilder,
          $$RemindersTableUpdateCompanionBuilder,
          (
            Reminder,
            BaseReferences<_$SoCunDatabase, $RemindersTable, Reminder>,
          ),
          Reminder,
          PrefetchHooks Function()
        > {
  $$RemindersTableTableManager(_$SoCunDatabase db, $RemindersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RemindersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RemindersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RemindersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> scheduledAt = const Value.absent(),
                Value<String> repeatType = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<bool> isSpecialDay = const Value.absent(),
                Value<String?> specialType = const Value.absent(),
              }) => RemindersCompanion(
                id: id,
                title: title,
                scheduledAt: scheduledAt,
                repeatType: repeatType,
                isEnabled: isEnabled,
                isSpecialDay: isSpecialDay,
                specialType: specialType,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required DateTime scheduledAt,
                Value<String> repeatType = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<bool> isSpecialDay = const Value.absent(),
                Value<String?> specialType = const Value.absent(),
              }) => RemindersCompanion.insert(
                id: id,
                title: title,
                scheduledAt: scheduledAt,
                repeatType: repeatType,
                isEnabled: isEnabled,
                isSpecialDay: isSpecialDay,
                specialType: specialType,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RemindersTable, Reminder>(table),
                  BaseReferences<_$SoCunDatabase, $RemindersTable, Reminder>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RemindersTableProcessedTableManager =
    ProcessedTableManager<
      _$SoCunDatabase,
      $RemindersTable,
      Reminder,
      $$RemindersTableFilterComposer,
      $$RemindersTableOrderingComposer,
      $$RemindersTableAnnotationComposer,
      $$RemindersTableCreateCompanionBuilder,
      $$RemindersTableUpdateCompanionBuilder,
      (Reminder, BaseReferences<_$SoCunDatabase, $RemindersTable, Reminder>),
      Reminder,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<int> dailyBudgetLimit,
      Value<int> monthlyBudgetLimit,
      Value<bool> dailyReminderEnabled,
      Value<int> dailyReminderHour,
      Value<int> dailyReminderMinute,
      Value<String> lastOpenedDate,
      Value<bool> hasTippedSupporter,
      Value<String> zodiacId,
      Value<String?> bookName,
      Value<String> localeCode,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<int> dailyBudgetLimit,
      Value<int> monthlyBudgetLimit,
      Value<bool> dailyReminderEnabled,
      Value<int> dailyReminderHour,
      Value<int> dailyReminderMinute,
      Value<String> lastOpenedDate,
      Value<bool> hasTippedSupporter,
      Value<String> zodiacId,
      Value<String?> bookName,
      Value<String> localeCode,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$SoCunDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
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

  ColumnFilters<int> get dailyBudgetLimit => $composableBuilder(
    column: $table.dailyBudgetLimit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthlyBudgetLimit => $composableBuilder(
    column: $table.monthlyBudgetLimit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dailyReminderEnabled => $composableBuilder(
    column: $table.dailyReminderEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyReminderHour => $composableBuilder(
    column: $table.dailyReminderHour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyReminderMinute => $composableBuilder(
    column: $table.dailyReminderMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastOpenedDate => $composableBuilder(
    column: $table.lastOpenedDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasTippedSupporter => $composableBuilder(
    column: $table.hasTippedSupporter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get zodiacId => $composableBuilder(
    column: $table.zodiacId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookName => $composableBuilder(
    column: $table.bookName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localeCode => $composableBuilder(
    column: $table.localeCode,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$SoCunDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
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

  ColumnOrderings<int> get dailyBudgetLimit => $composableBuilder(
    column: $table.dailyBudgetLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthlyBudgetLimit => $composableBuilder(
    column: $table.monthlyBudgetLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dailyReminderEnabled => $composableBuilder(
    column: $table.dailyReminderEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyReminderHour => $composableBuilder(
    column: $table.dailyReminderHour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyReminderMinute => $composableBuilder(
    column: $table.dailyReminderMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastOpenedDate => $composableBuilder(
    column: $table.lastOpenedDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasTippedSupporter => $composableBuilder(
    column: $table.hasTippedSupporter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get zodiacId => $composableBuilder(
    column: $table.zodiacId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookName => $composableBuilder(
    column: $table.bookName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localeCode => $composableBuilder(
    column: $table.localeCode,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$SoCunDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get dailyBudgetLimit => $composableBuilder(
    column: $table.dailyBudgetLimit,
    builder: (column) => column,
  );

  GeneratedColumn<int> get monthlyBudgetLimit => $composableBuilder(
    column: $table.monthlyBudgetLimit,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get dailyReminderEnabled => $composableBuilder(
    column: $table.dailyReminderEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dailyReminderHour => $composableBuilder(
    column: $table.dailyReminderHour,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dailyReminderMinute => $composableBuilder(
    column: $table.dailyReminderMinute,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastOpenedDate => $composableBuilder(
    column: $table.lastOpenedDate,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hasTippedSupporter => $composableBuilder(
    column: $table.hasTippedSupporter,
    builder: (column) => column,
  );

  GeneratedColumn<String> get zodiacId =>
      $composableBuilder(column: $table.zodiacId, builder: (column) => column);

  GeneratedColumn<String> get bookName =>
      $composableBuilder(column: $table.bookName, builder: (column) => column);

  GeneratedColumn<String> get localeCode => $composableBuilder(
    column: $table.localeCode,
    builder: (column) => column,
  );
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$SoCunDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$SoCunDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$SoCunDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> dailyBudgetLimit = const Value.absent(),
                Value<int> monthlyBudgetLimit = const Value.absent(),
                Value<bool> dailyReminderEnabled = const Value.absent(),
                Value<int> dailyReminderHour = const Value.absent(),
                Value<int> dailyReminderMinute = const Value.absent(),
                Value<String> lastOpenedDate = const Value.absent(),
                Value<bool> hasTippedSupporter = const Value.absent(),
                Value<String> zodiacId = const Value.absent(),
                Value<String?> bookName = const Value.absent(),
                Value<String> localeCode = const Value.absent(),
              }) => AppSettingsCompanion(
                id: id,
                dailyBudgetLimit: dailyBudgetLimit,
                monthlyBudgetLimit: monthlyBudgetLimit,
                dailyReminderEnabled: dailyReminderEnabled,
                dailyReminderHour: dailyReminderHour,
                dailyReminderMinute: dailyReminderMinute,
                lastOpenedDate: lastOpenedDate,
                hasTippedSupporter: hasTippedSupporter,
                zodiacId: zodiacId,
                bookName: bookName,
                localeCode: localeCode,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> dailyBudgetLimit = const Value.absent(),
                Value<int> monthlyBudgetLimit = const Value.absent(),
                Value<bool> dailyReminderEnabled = const Value.absent(),
                Value<int> dailyReminderHour = const Value.absent(),
                Value<int> dailyReminderMinute = const Value.absent(),
                Value<String> lastOpenedDate = const Value.absent(),
                Value<bool> hasTippedSupporter = const Value.absent(),
                Value<String> zodiacId = const Value.absent(),
                Value<String?> bookName = const Value.absent(),
                Value<String> localeCode = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                id: id,
                dailyBudgetLimit: dailyBudgetLimit,
                monthlyBudgetLimit: monthlyBudgetLimit,
                dailyReminderEnabled: dailyReminderEnabled,
                dailyReminderHour: dailyReminderHour,
                dailyReminderMinute: dailyReminderMinute,
                lastOpenedDate: lastOpenedDate,
                hasTippedSupporter: hasTippedSupporter,
                zodiacId: zodiacId,
                bookName: bookName,
                localeCode: localeCode,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSetting>(table),
                  BaseReferences<
                    _$SoCunDatabase,
                    $AppSettingsTable,
                    AppSetting
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$SoCunDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$SoCunDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;

class $SoCunDatabaseManager {
  final _$SoCunDatabase _db;
  $SoCunDatabaseManager(this._db);
  $$ExpensesTableTableManager get expenses =>
      $$ExpensesTableTableManager(_db, _db.expenses);
  $$RemindersTableTableManager get reminders =>
      $$RemindersTableTableManager(_db, _db.reminders);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}
