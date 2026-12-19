// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $WorkspacesTable extends Workspaces
    with TableInfo<$WorkspacesTable, Workspace> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkspacesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _companyNameMeta = const VerificationMeta(
    'companyName',
  );
  @override
  late final GeneratedColumn<String> companyName = GeneratedColumn<String>(
    'company_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('CRM TOOL'),
  );
  static const VerificationMeta _businessPhoneMeta = const VerificationMeta(
    'businessPhone',
  );
  @override
  late final GeneratedColumn<String> businessPhone = GeneratedColumn<String>(
    'business_phone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _businessAddressMeta = const VerificationMeta(
    'businessAddress',
  );
  @override
  late final GeneratedColumn<String> businessAddress = GeneratedColumn<String>(
    'business_address',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _gstinMeta = const VerificationMeta('gstin');
  @override
  late final GeneratedColumn<String> gstin = GeneratedColumn<String>(
    'gstin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _bankUpiDetailsMeta = const VerificationMeta(
    'bankUpiDetails',
  );
  @override
  late final GeneratedColumn<String> bankUpiDetails = GeneratedColumn<String>(
    'bank_upi_details',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    companyName,
    businessPhone,
    businessAddress,
    gstin,
    bankUpiDetails,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workspaces';
  @override
  VerificationContext validateIntegrity(
    Insertable<Workspace> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('company_name')) {
      context.handle(
        _companyNameMeta,
        companyName.isAcceptableOrUnknown(
          data['company_name']!,
          _companyNameMeta,
        ),
      );
    }
    if (data.containsKey('business_phone')) {
      context.handle(
        _businessPhoneMeta,
        businessPhone.isAcceptableOrUnknown(
          data['business_phone']!,
          _businessPhoneMeta,
        ),
      );
    }
    if (data.containsKey('business_address')) {
      context.handle(
        _businessAddressMeta,
        businessAddress.isAcceptableOrUnknown(
          data['business_address']!,
          _businessAddressMeta,
        ),
      );
    }
    if (data.containsKey('gstin')) {
      context.handle(
        _gstinMeta,
        gstin.isAcceptableOrUnknown(data['gstin']!, _gstinMeta),
      );
    }
    if (data.containsKey('bank_upi_details')) {
      context.handle(
        _bankUpiDetailsMeta,
        bankUpiDetails.isAcceptableOrUnknown(
          data['bank_upi_details']!,
          _bankUpiDetailsMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Workspace map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Workspace(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      companyName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}company_name'],
      )!,
      businessPhone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_phone'],
      )!,
      businessAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_address'],
      )!,
      gstin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gstin'],
      )!,
      bankUpiDetails: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank_upi_details'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $WorkspacesTable createAlias(String alias) {
    return $WorkspacesTable(attachedDatabase, alias);
  }
}

class Workspace extends DataClass implements Insertable<Workspace> {
  final String id;
  final String companyName;
  final String businessPhone;
  final String businessAddress;
  final String gstin;
  final String bankUpiDetails;
  final DateTime updatedAt;
  const Workspace({
    required this.id,
    required this.companyName,
    required this.businessPhone,
    required this.businessAddress,
    required this.gstin,
    required this.bankUpiDetails,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['company_name'] = Variable<String>(companyName);
    map['business_phone'] = Variable<String>(businessPhone);
    map['business_address'] = Variable<String>(businessAddress);
    map['gstin'] = Variable<String>(gstin);
    map['bank_upi_details'] = Variable<String>(bankUpiDetails);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  WorkspacesCompanion toCompanion(bool nullToAbsent) {
    return WorkspacesCompanion(
      id: Value(id),
      companyName: Value(companyName),
      businessPhone: Value(businessPhone),
      businessAddress: Value(businessAddress),
      gstin: Value(gstin),
      bankUpiDetails: Value(bankUpiDetails),
      updatedAt: Value(updatedAt),
    );
  }

  factory Workspace.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Workspace(
      id: serializer.fromJson<String>(json['id']),
      companyName: serializer.fromJson<String>(json['companyName']),
      businessPhone: serializer.fromJson<String>(json['businessPhone']),
      businessAddress: serializer.fromJson<String>(json['businessAddress']),
      gstin: serializer.fromJson<String>(json['gstin']),
      bankUpiDetails: serializer.fromJson<String>(json['bankUpiDetails']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'companyName': serializer.toJson<String>(companyName),
      'businessPhone': serializer.toJson<String>(businessPhone),
      'businessAddress': serializer.toJson<String>(businessAddress),
      'gstin': serializer.toJson<String>(gstin),
      'bankUpiDetails': serializer.toJson<String>(bankUpiDetails),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Workspace copyWith({
    String? id,
    String? companyName,
    String? businessPhone,
    String? businessAddress,
    String? gstin,
    String? bankUpiDetails,
    DateTime? updatedAt,
  }) => Workspace(
    id: id ?? this.id,
    companyName: companyName ?? this.companyName,
    businessPhone: businessPhone ?? this.businessPhone,
    businessAddress: businessAddress ?? this.businessAddress,
    gstin: gstin ?? this.gstin,
    bankUpiDetails: bankUpiDetails ?? this.bankUpiDetails,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Workspace copyWithCompanion(WorkspacesCompanion data) {
    return Workspace(
      id: data.id.present ? data.id.value : this.id,
      companyName: data.companyName.present
          ? data.companyName.value
          : this.companyName,
      businessPhone: data.businessPhone.present
          ? data.businessPhone.value
          : this.businessPhone,
      businessAddress: data.businessAddress.present
          ? data.businessAddress.value
          : this.businessAddress,
      gstin: data.gstin.present ? data.gstin.value : this.gstin,
      bankUpiDetails: data.bankUpiDetails.present
          ? data.bankUpiDetails.value
          : this.bankUpiDetails,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Workspace(')
          ..write('id: $id, ')
          ..write('companyName: $companyName, ')
          ..write('businessPhone: $businessPhone, ')
          ..write('businessAddress: $businessAddress, ')
          ..write('gstin: $gstin, ')
          ..write('bankUpiDetails: $bankUpiDetails, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    companyName,
    businessPhone,
    businessAddress,
    gstin,
    bankUpiDetails,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Workspace &&
          other.id == this.id &&
          other.companyName == this.companyName &&
          other.businessPhone == this.businessPhone &&
          other.businessAddress == this.businessAddress &&
          other.gstin == this.gstin &&
          other.bankUpiDetails == this.bankUpiDetails &&
          other.updatedAt == this.updatedAt);
}

class WorkspacesCompanion extends UpdateCompanion<Workspace> {
  final Value<String> id;
  final Value<String> companyName;
  final Value<String> businessPhone;
  final Value<String> businessAddress;
  final Value<String> gstin;
  final Value<String> bankUpiDetails;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const WorkspacesCompanion({
    this.id = const Value.absent(),
    this.companyName = const Value.absent(),
    this.businessPhone = const Value.absent(),
    this.businessAddress = const Value.absent(),
    this.gstin = const Value.absent(),
    this.bankUpiDetails = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkspacesCompanion.insert({
    required String id,
    this.companyName = const Value.absent(),
    this.businessPhone = const Value.absent(),
    this.businessAddress = const Value.absent(),
    this.gstin = const Value.absent(),
    this.bankUpiDetails = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt);
  static Insertable<Workspace> custom({
    Expression<String>? id,
    Expression<String>? companyName,
    Expression<String>? businessPhone,
    Expression<String>? businessAddress,
    Expression<String>? gstin,
    Expression<String>? bankUpiDetails,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (companyName != null) 'company_name': companyName,
      if (businessPhone != null) 'business_phone': businessPhone,
      if (businessAddress != null) 'business_address': businessAddress,
      if (gstin != null) 'gstin': gstin,
      if (bankUpiDetails != null) 'bank_upi_details': bankUpiDetails,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkspacesCompanion copyWith({
    Value<String>? id,
    Value<String>? companyName,
    Value<String>? businessPhone,
    Value<String>? businessAddress,
    Value<String>? gstin,
    Value<String>? bankUpiDetails,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return WorkspacesCompanion(
      id: id ?? this.id,
      companyName: companyName ?? this.companyName,
      businessPhone: businessPhone ?? this.businessPhone,
      businessAddress: businessAddress ?? this.businessAddress,
      gstin: gstin ?? this.gstin,
      bankUpiDetails: bankUpiDetails ?? this.bankUpiDetails,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (companyName.present) {
      map['company_name'] = Variable<String>(companyName.value);
    }
    if (businessPhone.present) {
      map['business_phone'] = Variable<String>(businessPhone.value);
    }
    if (businessAddress.present) {
      map['business_address'] = Variable<String>(businessAddress.value);
    }
    if (gstin.present) {
      map['gstin'] = Variable<String>(gstin.value);
    }
    if (bankUpiDetails.present) {
      map['bank_upi_details'] = Variable<String>(bankUpiDetails.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkspacesCompanion(')
          ..write('id: $id, ')
          ..write('companyName: $companyName, ')
          ..write('businessPhone: $businessPhone, ')
          ..write('businessAddress: $businessAddress, ')
          ..write('gstin: $gstin, ')
          ..write('bankUpiDetails: $bankUpiDetails, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ClientsTable extends Clients with TableInfo<$ClientsTable, Client> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClientsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localityMeta = const VerificationMeta(
    'locality',
  );
  @override
  late final GeneratedColumn<String> locality = GeneratedColumn<String>(
    'locality',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _companyNameMeta = const VerificationMeta(
    'companyName',
  );
  @override
  late final GeneratedColumn<String> companyName = GeneratedColumn<String>(
    'company_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _gstinMeta = const VerificationMeta('gstin');
  @override
  late final GeneratedColumn<String> gstin = GeneratedColumn<String>(
    'gstin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    workspaceId,
    name,
    phone,
    locality,
    companyName,
    gstin,
    isDeleted,
    deletedAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'clients';
  @override
  VerificationContext validateIntegrity(
    Insertable<Client> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    } else if (isInserting) {
      context.missing(_phoneMeta);
    }
    if (data.containsKey('locality')) {
      context.handle(
        _localityMeta,
        locality.isAcceptableOrUnknown(data['locality']!, _localityMeta),
      );
    }
    if (data.containsKey('company_name')) {
      context.handle(
        _companyNameMeta,
        companyName.isAcceptableOrUnknown(
          data['company_name']!,
          _companyNameMeta,
        ),
      );
    }
    if (data.containsKey('gstin')) {
      context.handle(
        _gstinMeta,
        gstin.isAcceptableOrUnknown(data['gstin']!, _gstinMeta),
      );
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Client map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Client(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      )!,
      locality: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locality'],
      )!,
      companyName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}company_name'],
      )!,
      gstin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gstin'],
      )!,
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ClientsTable createAlias(String alias) {
    return $ClientsTable(attachedDatabase, alias);
  }
}

class Client extends DataClass implements Insertable<Client> {
  final String id;
  final String workspaceId;
  final String name;
  final String phone;
  final String locality;
  final String companyName;
  final String gstin;
  final bool isDeleted;
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Client({
    required this.id,
    required this.workspaceId,
    required this.name,
    required this.phone,
    required this.locality,
    required this.companyName,
    required this.gstin,
    required this.isDeleted,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['workspace_id'] = Variable<String>(workspaceId);
    map['name'] = Variable<String>(name);
    map['phone'] = Variable<String>(phone);
    map['locality'] = Variable<String>(locality);
    map['company_name'] = Variable<String>(companyName);
    map['gstin'] = Variable<String>(gstin);
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ClientsCompanion toCompanion(bool nullToAbsent) {
    return ClientsCompanion(
      id: Value(id),
      workspaceId: Value(workspaceId),
      name: Value(name),
      phone: Value(phone),
      locality: Value(locality),
      companyName: Value(companyName),
      gstin: Value(gstin),
      isDeleted: Value(isDeleted),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Client.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Client(
      id: serializer.fromJson<String>(json['id']),
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      name: serializer.fromJson<String>(json['name']),
      phone: serializer.fromJson<String>(json['phone']),
      locality: serializer.fromJson<String>(json['locality']),
      companyName: serializer.fromJson<String>(json['companyName']),
      gstin: serializer.fromJson<String>(json['gstin']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'workspaceId': serializer.toJson<String>(workspaceId),
      'name': serializer.toJson<String>(name),
      'phone': serializer.toJson<String>(phone),
      'locality': serializer.toJson<String>(locality),
      'companyName': serializer.toJson<String>(companyName),
      'gstin': serializer.toJson<String>(gstin),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Client copyWith({
    String? id,
    String? workspaceId,
    String? name,
    String? phone,
    String? locality,
    String? companyName,
    String? gstin,
    bool? isDeleted,
    Value<DateTime?> deletedAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Client(
    id: id ?? this.id,
    workspaceId: workspaceId ?? this.workspaceId,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    locality: locality ?? this.locality,
    companyName: companyName ?? this.companyName,
    gstin: gstin ?? this.gstin,
    isDeleted: isDeleted ?? this.isDeleted,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Client copyWithCompanion(ClientsCompanion data) {
    return Client(
      id: data.id.present ? data.id.value : this.id,
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      name: data.name.present ? data.name.value : this.name,
      phone: data.phone.present ? data.phone.value : this.phone,
      locality: data.locality.present ? data.locality.value : this.locality,
      companyName: data.companyName.present
          ? data.companyName.value
          : this.companyName,
      gstin: data.gstin.present ? data.gstin.value : this.gstin,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Client(')
          ..write('id: $id, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('locality: $locality, ')
          ..write('companyName: $companyName, ')
          ..write('gstin: $gstin, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    workspaceId,
    name,
    phone,
    locality,
    companyName,
    gstin,
    isDeleted,
    deletedAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Client &&
          other.id == this.id &&
          other.workspaceId == this.workspaceId &&
          other.name == this.name &&
          other.phone == this.phone &&
          other.locality == this.locality &&
          other.companyName == this.companyName &&
          other.gstin == this.gstin &&
          other.isDeleted == this.isDeleted &&
          other.deletedAt == this.deletedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ClientsCompanion extends UpdateCompanion<Client> {
  final Value<String> id;
  final Value<String> workspaceId;
  final Value<String> name;
  final Value<String> phone;
  final Value<String> locality;
  final Value<String> companyName;
  final Value<String> gstin;
  final Value<bool> isDeleted;
  final Value<DateTime?> deletedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ClientsCompanion({
    this.id = const Value.absent(),
    this.workspaceId = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.locality = const Value.absent(),
    this.companyName = const Value.absent(),
    this.gstin = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClientsCompanion.insert({
    required String id,
    required String workspaceId,
    required String name,
    required String phone,
    this.locality = const Value.absent(),
    this.companyName = const Value.absent(),
    this.gstin = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       workspaceId = Value(workspaceId),
       name = Value(name),
       phone = Value(phone),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Client> custom({
    Expression<String>? id,
    Expression<String>? workspaceId,
    Expression<String>? name,
    Expression<String>? phone,
    Expression<String>? locality,
    Expression<String>? companyName,
    Expression<String>? gstin,
    Expression<bool>? isDeleted,
    Expression<DateTime>? deletedAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (locality != null) 'locality': locality,
      if (companyName != null) 'company_name': companyName,
      if (gstin != null) 'gstin': gstin,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClientsCompanion copyWith({
    Value<String>? id,
    Value<String>? workspaceId,
    Value<String>? name,
    Value<String>? phone,
    Value<String>? locality,
    Value<String>? companyName,
    Value<String>? gstin,
    Value<bool>? isDeleted,
    Value<DateTime?>? deletedAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ClientsCompanion(
      id: id ?? this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      locality: locality ?? this.locality,
      companyName: companyName ?? this.companyName,
      gstin: gstin ?? this.gstin,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (locality.present) {
      map['locality'] = Variable<String>(locality.value);
    }
    if (companyName.present) {
      map['company_name'] = Variable<String>(companyName.value);
    }
    if (gstin.present) {
      map['gstin'] = Variable<String>(gstin.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClientsCompanion(')
          ..write('id: $id, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('locality: $locality, ')
          ..write('companyName: $companyName, ')
          ..write('gstin: $gstin, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DealsTable extends Deals with TableInfo<$DealsTable, Deal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DealsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clientIdMeta = const VerificationMeta(
    'clientId',
  );
  @override
  late final GeneratedColumn<String> clientId = GeneratedColumn<String>(
    'client_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workTitleMeta = const VerificationMeta(
    'workTitle',
  );
  @override
  late final GeneratedColumn<String> workTitle = GeneratedColumn<String>(
    'work_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stageMeta = const VerificationMeta('stage');
  @override
  late final GeneratedColumn<String> stage = GeneratedColumn<String>(
    'stage',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('New Inquiry'),
  );
  static const VerificationMeta _quotedAmountPaiseMeta = const VerificationMeta(
    'quotedAmountPaise',
  );
  @override
  late final GeneratedColumn<int> quotedAmountPaise = GeneratedColumn<int>(
    'quoted_amount_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _confirmedAmountPaiseMeta =
      const VerificationMeta('confirmedAmountPaise');
  @override
  late final GeneratedColumn<int> confirmedAmountPaise = GeneratedColumn<int>(
    'confirmed_amount_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _amountLockedMeta = const VerificationMeta(
    'amountLocked',
  );
  @override
  late final GeneratedColumn<bool> amountLocked = GeneratedColumn<bool>(
    'amount_locked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("amount_locked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _receivedAmountPaiseMeta =
      const VerificationMeta('receivedAmountPaise');
  @override
  late final GeneratedColumn<int> receivedAmountPaise = GeneratedColumn<int>(
    'received_amount_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _externalQuoteRefMeta = const VerificationMeta(
    'externalQuoteRef',
  );
  @override
  late final GeneratedColumn<String> externalQuoteRef = GeneratedColumn<String>(
    'external_quote_ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _lostReasonMeta = const VerificationMeta(
    'lostReason',
  );
  @override
  late final GeneratedColumn<String> lostReason = GeneratedColumn<String>(
    'lost_reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _nextFollowupDateMeta = const VerificationMeta(
    'nextFollowupDate',
  );
  @override
  late final GeneratedColumn<String> nextFollowupDate = GeneratedColumn<String>(
    'next_followup_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reminderTimeMeta = const VerificationMeta(
    'reminderTime',
  );
  @override
  late final GeneratedColumn<String> reminderTime = GeneratedColumn<String>(
    'reminder_time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    workspaceId,
    clientId,
    workTitle,
    stage,
    quotedAmountPaise,
    confirmedAmountPaise,
    amountLocked,
    receivedAmountPaise,
    externalQuoteRef,
    notes,
    lostReason,
    nextFollowupDate,
    reminderTime,
    isDeleted,
    deletedAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deals';
  @override
  VerificationContext validateIntegrity(
    Insertable<Deal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('client_id')) {
      context.handle(
        _clientIdMeta,
        clientId.isAcceptableOrUnknown(data['client_id']!, _clientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_clientIdMeta);
    }
    if (data.containsKey('work_title')) {
      context.handle(
        _workTitleMeta,
        workTitle.isAcceptableOrUnknown(data['work_title']!, _workTitleMeta),
      );
    } else if (isInserting) {
      context.missing(_workTitleMeta);
    }
    if (data.containsKey('stage')) {
      context.handle(
        _stageMeta,
        stage.isAcceptableOrUnknown(data['stage']!, _stageMeta),
      );
    }
    if (data.containsKey('quoted_amount_paise')) {
      context.handle(
        _quotedAmountPaiseMeta,
        quotedAmountPaise.isAcceptableOrUnknown(
          data['quoted_amount_paise']!,
          _quotedAmountPaiseMeta,
        ),
      );
    }
    if (data.containsKey('confirmed_amount_paise')) {
      context.handle(
        _confirmedAmountPaiseMeta,
        confirmedAmountPaise.isAcceptableOrUnknown(
          data['confirmed_amount_paise']!,
          _confirmedAmountPaiseMeta,
        ),
      );
    }
    if (data.containsKey('amount_locked')) {
      context.handle(
        _amountLockedMeta,
        amountLocked.isAcceptableOrUnknown(
          data['amount_locked']!,
          _amountLockedMeta,
        ),
      );
    }
    if (data.containsKey('received_amount_paise')) {
      context.handle(
        _receivedAmountPaiseMeta,
        receivedAmountPaise.isAcceptableOrUnknown(
          data['received_amount_paise']!,
          _receivedAmountPaiseMeta,
        ),
      );
    }
    if (data.containsKey('external_quote_ref')) {
      context.handle(
        _externalQuoteRefMeta,
        externalQuoteRef.isAcceptableOrUnknown(
          data['external_quote_ref']!,
          _externalQuoteRefMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('lost_reason')) {
      context.handle(
        _lostReasonMeta,
        lostReason.isAcceptableOrUnknown(data['lost_reason']!, _lostReasonMeta),
      );
    }
    if (data.containsKey('next_followup_date')) {
      context.handle(
        _nextFollowupDateMeta,
        nextFollowupDate.isAcceptableOrUnknown(
          data['next_followup_date']!,
          _nextFollowupDateMeta,
        ),
      );
    }
    if (data.containsKey('reminder_time')) {
      context.handle(
        _reminderTimeMeta,
        reminderTime.isAcceptableOrUnknown(
          data['reminder_time']!,
          _reminderTimeMeta,
        ),
      );
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Deal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Deal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      clientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_id'],
      )!,
      workTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}work_title'],
      )!,
      stage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stage'],
      )!,
      quotedAmountPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quoted_amount_paise'],
      )!,
      confirmedAmountPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}confirmed_amount_paise'],
      )!,
      amountLocked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}amount_locked'],
      )!,
      receivedAmountPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}received_amount_paise'],
      )!,
      externalQuoteRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_quote_ref'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      lostReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lost_reason'],
      )!,
      nextFollowupDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}next_followup_date'],
      ),
      reminderTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder_time'],
      ),
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DealsTable createAlias(String alias) {
    return $DealsTable(attachedDatabase, alias);
  }
}

class Deal extends DataClass implements Insertable<Deal> {
  final String id;
  final String workspaceId;
  final String clientId;
  final String workTitle;
  final String stage;
  final int quotedAmountPaise;
  final int confirmedAmountPaise;
  final bool amountLocked;
  final int receivedAmountPaise;
  final String externalQuoteRef;
  final String notes;
  final String lostReason;
  final String? nextFollowupDate;
  final String? reminderTime;
  final bool isDeleted;
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Deal({
    required this.id,
    required this.workspaceId,
    required this.clientId,
    required this.workTitle,
    required this.stage,
    required this.quotedAmountPaise,
    required this.confirmedAmountPaise,
    required this.amountLocked,
    required this.receivedAmountPaise,
    required this.externalQuoteRef,
    required this.notes,
    required this.lostReason,
    this.nextFollowupDate,
    this.reminderTime,
    required this.isDeleted,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['workspace_id'] = Variable<String>(workspaceId);
    map['client_id'] = Variable<String>(clientId);
    map['work_title'] = Variable<String>(workTitle);
    map['stage'] = Variable<String>(stage);
    map['quoted_amount_paise'] = Variable<int>(quotedAmountPaise);
    map['confirmed_amount_paise'] = Variable<int>(confirmedAmountPaise);
    map['amount_locked'] = Variable<bool>(amountLocked);
    map['received_amount_paise'] = Variable<int>(receivedAmountPaise);
    map['external_quote_ref'] = Variable<String>(externalQuoteRef);
    map['notes'] = Variable<String>(notes);
    map['lost_reason'] = Variable<String>(lostReason);
    if (!nullToAbsent || nextFollowupDate != null) {
      map['next_followup_date'] = Variable<String>(nextFollowupDate);
    }
    if (!nullToAbsent || reminderTime != null) {
      map['reminder_time'] = Variable<String>(reminderTime);
    }
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  DealsCompanion toCompanion(bool nullToAbsent) {
    return DealsCompanion(
      id: Value(id),
      workspaceId: Value(workspaceId),
      clientId: Value(clientId),
      workTitle: Value(workTitle),
      stage: Value(stage),
      quotedAmountPaise: Value(quotedAmountPaise),
      confirmedAmountPaise: Value(confirmedAmountPaise),
      amountLocked: Value(amountLocked),
      receivedAmountPaise: Value(receivedAmountPaise),
      externalQuoteRef: Value(externalQuoteRef),
      notes: Value(notes),
      lostReason: Value(lostReason),
      nextFollowupDate: nextFollowupDate == null && nullToAbsent
          ? const Value.absent()
          : Value(nextFollowupDate),
      reminderTime: reminderTime == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderTime),
      isDeleted: Value(isDeleted),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Deal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Deal(
      id: serializer.fromJson<String>(json['id']),
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      clientId: serializer.fromJson<String>(json['clientId']),
      workTitle: serializer.fromJson<String>(json['workTitle']),
      stage: serializer.fromJson<String>(json['stage']),
      quotedAmountPaise: serializer.fromJson<int>(json['quotedAmountPaise']),
      confirmedAmountPaise: serializer.fromJson<int>(
        json['confirmedAmountPaise'],
      ),
      amountLocked: serializer.fromJson<bool>(json['amountLocked']),
      receivedAmountPaise: serializer.fromJson<int>(
        json['receivedAmountPaise'],
      ),
      externalQuoteRef: serializer.fromJson<String>(json['externalQuoteRef']),
      notes: serializer.fromJson<String>(json['notes']),
      lostReason: serializer.fromJson<String>(json['lostReason']),
      nextFollowupDate: serializer.fromJson<String?>(json['nextFollowupDate']),
      reminderTime: serializer.fromJson<String?>(json['reminderTime']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'workspaceId': serializer.toJson<String>(workspaceId),
      'clientId': serializer.toJson<String>(clientId),
      'workTitle': serializer.toJson<String>(workTitle),
      'stage': serializer.toJson<String>(stage),
      'quotedAmountPaise': serializer.toJson<int>(quotedAmountPaise),
      'confirmedAmountPaise': serializer.toJson<int>(confirmedAmountPaise),
      'amountLocked': serializer.toJson<bool>(amountLocked),
      'receivedAmountPaise': serializer.toJson<int>(receivedAmountPaise),
      'externalQuoteRef': serializer.toJson<String>(externalQuoteRef),
      'notes': serializer.toJson<String>(notes),
      'lostReason': serializer.toJson<String>(lostReason),
      'nextFollowupDate': serializer.toJson<String?>(nextFollowupDate),
      'reminderTime': serializer.toJson<String?>(reminderTime),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Deal copyWith({
    String? id,
    String? workspaceId,
    String? clientId,
    String? workTitle,
    String? stage,
    int? quotedAmountPaise,
    int? confirmedAmountPaise,
    bool? amountLocked,
    int? receivedAmountPaise,
    String? externalQuoteRef,
    String? notes,
    String? lostReason,
    Value<String?> nextFollowupDate = const Value.absent(),
    Value<String?> reminderTime = const Value.absent(),
    bool? isDeleted,
    Value<DateTime?> deletedAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Deal(
    id: id ?? this.id,
    workspaceId: workspaceId ?? this.workspaceId,
    clientId: clientId ?? this.clientId,
    workTitle: workTitle ?? this.workTitle,
    stage: stage ?? this.stage,
    quotedAmountPaise: quotedAmountPaise ?? this.quotedAmountPaise,
    confirmedAmountPaise: confirmedAmountPaise ?? this.confirmedAmountPaise,
    amountLocked: amountLocked ?? this.amountLocked,
    receivedAmountPaise: receivedAmountPaise ?? this.receivedAmountPaise,
    externalQuoteRef: externalQuoteRef ?? this.externalQuoteRef,
    notes: notes ?? this.notes,
    lostReason: lostReason ?? this.lostReason,
    nextFollowupDate: nextFollowupDate.present
        ? nextFollowupDate.value
        : this.nextFollowupDate,
    reminderTime: reminderTime.present ? reminderTime.value : this.reminderTime,
    isDeleted: isDeleted ?? this.isDeleted,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Deal copyWithCompanion(DealsCompanion data) {
    return Deal(
      id: data.id.present ? data.id.value : this.id,
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      clientId: data.clientId.present ? data.clientId.value : this.clientId,
      workTitle: data.workTitle.present ? data.workTitle.value : this.workTitle,
      stage: data.stage.present ? data.stage.value : this.stage,
      quotedAmountPaise: data.quotedAmountPaise.present
          ? data.quotedAmountPaise.value
          : this.quotedAmountPaise,
      confirmedAmountPaise: data.confirmedAmountPaise.present
          ? data.confirmedAmountPaise.value
          : this.confirmedAmountPaise,
      amountLocked: data.amountLocked.present
          ? data.amountLocked.value
          : this.amountLocked,
      receivedAmountPaise: data.receivedAmountPaise.present
          ? data.receivedAmountPaise.value
          : this.receivedAmountPaise,
      externalQuoteRef: data.externalQuoteRef.present
          ? data.externalQuoteRef.value
          : this.externalQuoteRef,
      notes: data.notes.present ? data.notes.value : this.notes,
      lostReason: data.lostReason.present
          ? data.lostReason.value
          : this.lostReason,
      nextFollowupDate: data.nextFollowupDate.present
          ? data.nextFollowupDate.value
          : this.nextFollowupDate,
      reminderTime: data.reminderTime.present
          ? data.reminderTime.value
          : this.reminderTime,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Deal(')
          ..write('id: $id, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('clientId: $clientId, ')
          ..write('workTitle: $workTitle, ')
          ..write('stage: $stage, ')
          ..write('quotedAmountPaise: $quotedAmountPaise, ')
          ..write('confirmedAmountPaise: $confirmedAmountPaise, ')
          ..write('amountLocked: $amountLocked, ')
          ..write('receivedAmountPaise: $receivedAmountPaise, ')
          ..write('externalQuoteRef: $externalQuoteRef, ')
          ..write('notes: $notes, ')
          ..write('lostReason: $lostReason, ')
          ..write('nextFollowupDate: $nextFollowupDate, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    workspaceId,
    clientId,
    workTitle,
    stage,
    quotedAmountPaise,
    confirmedAmountPaise,
    amountLocked,
    receivedAmountPaise,
    externalQuoteRef,
    notes,
    lostReason,
    nextFollowupDate,
    reminderTime,
    isDeleted,
    deletedAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Deal &&
          other.id == this.id &&
          other.workspaceId == this.workspaceId &&
          other.clientId == this.clientId &&
          other.workTitle == this.workTitle &&
          other.stage == this.stage &&
          other.quotedAmountPaise == this.quotedAmountPaise &&
          other.confirmedAmountPaise == this.confirmedAmountPaise &&
          other.amountLocked == this.amountLocked &&
          other.receivedAmountPaise == this.receivedAmountPaise &&
          other.externalQuoteRef == this.externalQuoteRef &&
          other.notes == this.notes &&
          other.lostReason == this.lostReason &&
          other.nextFollowupDate == this.nextFollowupDate &&
          other.reminderTime == this.reminderTime &&
          other.isDeleted == this.isDeleted &&
          other.deletedAt == this.deletedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class DealsCompanion extends UpdateCompanion<Deal> {
  final Value<String> id;
  final Value<String> workspaceId;
  final Value<String> clientId;
  final Value<String> workTitle;
  final Value<String> stage;
  final Value<int> quotedAmountPaise;
  final Value<int> confirmedAmountPaise;
  final Value<bool> amountLocked;
  final Value<int> receivedAmountPaise;
  final Value<String> externalQuoteRef;
  final Value<String> notes;
  final Value<String> lostReason;
  final Value<String?> nextFollowupDate;
  final Value<String?> reminderTime;
  final Value<bool> isDeleted;
  final Value<DateTime?> deletedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const DealsCompanion({
    this.id = const Value.absent(),
    this.workspaceId = const Value.absent(),
    this.clientId = const Value.absent(),
    this.workTitle = const Value.absent(),
    this.stage = const Value.absent(),
    this.quotedAmountPaise = const Value.absent(),
    this.confirmedAmountPaise = const Value.absent(),
    this.amountLocked = const Value.absent(),
    this.receivedAmountPaise = const Value.absent(),
    this.externalQuoteRef = const Value.absent(),
    this.notes = const Value.absent(),
    this.lostReason = const Value.absent(),
    this.nextFollowupDate = const Value.absent(),
    this.reminderTime = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DealsCompanion.insert({
    required String id,
    required String workspaceId,
    required String clientId,
    required String workTitle,
    this.stage = const Value.absent(),
    this.quotedAmountPaise = const Value.absent(),
    this.confirmedAmountPaise = const Value.absent(),
    this.amountLocked = const Value.absent(),
    this.receivedAmountPaise = const Value.absent(),
    this.externalQuoteRef = const Value.absent(),
    this.notes = const Value.absent(),
    this.lostReason = const Value.absent(),
    this.nextFollowupDate = const Value.absent(),
    this.reminderTime = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       workspaceId = Value(workspaceId),
       clientId = Value(clientId),
       workTitle = Value(workTitle),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Deal> custom({
    Expression<String>? id,
    Expression<String>? workspaceId,
    Expression<String>? clientId,
    Expression<String>? workTitle,
    Expression<String>? stage,
    Expression<int>? quotedAmountPaise,
    Expression<int>? confirmedAmountPaise,
    Expression<bool>? amountLocked,
    Expression<int>? receivedAmountPaise,
    Expression<String>? externalQuoteRef,
    Expression<String>? notes,
    Expression<String>? lostReason,
    Expression<String>? nextFollowupDate,
    Expression<String>? reminderTime,
    Expression<bool>? isDeleted,
    Expression<DateTime>? deletedAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (clientId != null) 'client_id': clientId,
      if (workTitle != null) 'work_title': workTitle,
      if (stage != null) 'stage': stage,
      if (quotedAmountPaise != null) 'quoted_amount_paise': quotedAmountPaise,
      if (confirmedAmountPaise != null)
        'confirmed_amount_paise': confirmedAmountPaise,
      if (amountLocked != null) 'amount_locked': amountLocked,
      if (receivedAmountPaise != null)
        'received_amount_paise': receivedAmountPaise,
      if (externalQuoteRef != null) 'external_quote_ref': externalQuoteRef,
      if (notes != null) 'notes': notes,
      if (lostReason != null) 'lost_reason': lostReason,
      if (nextFollowupDate != null) 'next_followup_date': nextFollowupDate,
      if (reminderTime != null) 'reminder_time': reminderTime,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DealsCompanion copyWith({
    Value<String>? id,
    Value<String>? workspaceId,
    Value<String>? clientId,
    Value<String>? workTitle,
    Value<String>? stage,
    Value<int>? quotedAmountPaise,
    Value<int>? confirmedAmountPaise,
    Value<bool>? amountLocked,
    Value<int>? receivedAmountPaise,
    Value<String>? externalQuoteRef,
    Value<String>? notes,
    Value<String>? lostReason,
    Value<String?>? nextFollowupDate,
    Value<String?>? reminderTime,
    Value<bool>? isDeleted,
    Value<DateTime?>? deletedAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return DealsCompanion(
      id: id ?? this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      clientId: clientId ?? this.clientId,
      workTitle: workTitle ?? this.workTitle,
      stage: stage ?? this.stage,
      quotedAmountPaise: quotedAmountPaise ?? this.quotedAmountPaise,
      confirmedAmountPaise: confirmedAmountPaise ?? this.confirmedAmountPaise,
      amountLocked: amountLocked ?? this.amountLocked,
      receivedAmountPaise: receivedAmountPaise ?? this.receivedAmountPaise,
      externalQuoteRef: externalQuoteRef ?? this.externalQuoteRef,
      notes: notes ?? this.notes,
      lostReason: lostReason ?? this.lostReason,
      nextFollowupDate: nextFollowupDate ?? this.nextFollowupDate,
      reminderTime: reminderTime ?? this.reminderTime,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (clientId.present) {
      map['client_id'] = Variable<String>(clientId.value);
    }
    if (workTitle.present) {
      map['work_title'] = Variable<String>(workTitle.value);
    }
    if (stage.present) {
      map['stage'] = Variable<String>(stage.value);
    }
    if (quotedAmountPaise.present) {
      map['quoted_amount_paise'] = Variable<int>(quotedAmountPaise.value);
    }
    if (confirmedAmountPaise.present) {
      map['confirmed_amount_paise'] = Variable<int>(confirmedAmountPaise.value);
    }
    if (amountLocked.present) {
      map['amount_locked'] = Variable<bool>(amountLocked.value);
    }
    if (receivedAmountPaise.present) {
      map['received_amount_paise'] = Variable<int>(receivedAmountPaise.value);
    }
    if (externalQuoteRef.present) {
      map['external_quote_ref'] = Variable<String>(externalQuoteRef.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (lostReason.present) {
      map['lost_reason'] = Variable<String>(lostReason.value);
    }
    if (nextFollowupDate.present) {
      map['next_followup_date'] = Variable<String>(nextFollowupDate.value);
    }
    if (reminderTime.present) {
      map['reminder_time'] = Variable<String>(reminderTime.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DealsCompanion(')
          ..write('id: $id, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('clientId: $clientId, ')
          ..write('workTitle: $workTitle, ')
          ..write('stage: $stage, ')
          ..write('quotedAmountPaise: $quotedAmountPaise, ')
          ..write('confirmedAmountPaise: $confirmedAmountPaise, ')
          ..write('amountLocked: $amountLocked, ')
          ..write('receivedAmountPaise: $receivedAmountPaise, ')
          ..write('externalQuoteRef: $externalQuoteRef, ')
          ..write('notes: $notes, ')
          ..write('lostReason: $lostReason, ')
          ..write('nextFollowupDate: $nextFollowupDate, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DealActivitiesTable extends DealActivities
    with TableInfo<$DealActivitiesTable, DealActivity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DealActivitiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dealIdMeta = const VerificationMeta('dealId');
  @override
  late final GeneratedColumn<String> dealId = GeneratedColumn<String>(
    'deal_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activityTypeMeta = const VerificationMeta(
    'activityType',
  );
  @override
  late final GeneratedColumn<String> activityType = GeneratedColumn<String>(
    'activity_type',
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    workspaceId,
    dealId,
    activityType,
    note,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deal_activities';
  @override
  VerificationContext validateIntegrity(
    Insertable<DealActivity> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('deal_id')) {
      context.handle(
        _dealIdMeta,
        dealId.isAcceptableOrUnknown(data['deal_id']!, _dealIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dealIdMeta);
    }
    if (data.containsKey('activity_type')) {
      context.handle(
        _activityTypeMeta,
        activityType.isAcceptableOrUnknown(
          data['activity_type']!,
          _activityTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_activityTypeMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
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
  DealActivity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DealActivity(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      dealId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deal_id'],
      )!,
      activityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_type'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $DealActivitiesTable createAlias(String alias) {
    return $DealActivitiesTable(attachedDatabase, alias);
  }
}

class DealActivity extends DataClass implements Insertable<DealActivity> {
  final String id;
  final String workspaceId;
  final String dealId;
  final String activityType;
  final String note;
  final DateTime createdAt;
  const DealActivity({
    required this.id,
    required this.workspaceId,
    required this.dealId,
    required this.activityType,
    required this.note,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['workspace_id'] = Variable<String>(workspaceId);
    map['deal_id'] = Variable<String>(dealId);
    map['activity_type'] = Variable<String>(activityType);
    map['note'] = Variable<String>(note);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  DealActivitiesCompanion toCompanion(bool nullToAbsent) {
    return DealActivitiesCompanion(
      id: Value(id),
      workspaceId: Value(workspaceId),
      dealId: Value(dealId),
      activityType: Value(activityType),
      note: Value(note),
      createdAt: Value(createdAt),
    );
  }

  factory DealActivity.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DealActivity(
      id: serializer.fromJson<String>(json['id']),
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      dealId: serializer.fromJson<String>(json['dealId']),
      activityType: serializer.fromJson<String>(json['activityType']),
      note: serializer.fromJson<String>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'workspaceId': serializer.toJson<String>(workspaceId),
      'dealId': serializer.toJson<String>(dealId),
      'activityType': serializer.toJson<String>(activityType),
      'note': serializer.toJson<String>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DealActivity copyWith({
    String? id,
    String? workspaceId,
    String? dealId,
    String? activityType,
    String? note,
    DateTime? createdAt,
  }) => DealActivity(
    id: id ?? this.id,
    workspaceId: workspaceId ?? this.workspaceId,
    dealId: dealId ?? this.dealId,
    activityType: activityType ?? this.activityType,
    note: note ?? this.note,
    createdAt: createdAt ?? this.createdAt,
  );
  DealActivity copyWithCompanion(DealActivitiesCompanion data) {
    return DealActivity(
      id: data.id.present ? data.id.value : this.id,
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      dealId: data.dealId.present ? data.dealId.value : this.dealId,
      activityType: data.activityType.present
          ? data.activityType.value
          : this.activityType,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DealActivity(')
          ..write('id: $id, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('dealId: $dealId, ')
          ..write('activityType: $activityType, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, workspaceId, dealId, activityType, note, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DealActivity &&
          other.id == this.id &&
          other.workspaceId == this.workspaceId &&
          other.dealId == this.dealId &&
          other.activityType == this.activityType &&
          other.note == this.note &&
          other.createdAt == this.createdAt);
}

class DealActivitiesCompanion extends UpdateCompanion<DealActivity> {
  final Value<String> id;
  final Value<String> workspaceId;
  final Value<String> dealId;
  final Value<String> activityType;
  final Value<String> note;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const DealActivitiesCompanion({
    this.id = const Value.absent(),
    this.workspaceId = const Value.absent(),
    this.dealId = const Value.absent(),
    this.activityType = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DealActivitiesCompanion.insert({
    required String id,
    required String workspaceId,
    required String dealId,
    required String activityType,
    required String note,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       workspaceId = Value(workspaceId),
       dealId = Value(dealId),
       activityType = Value(activityType),
       note = Value(note),
       createdAt = Value(createdAt);
  static Insertable<DealActivity> custom({
    Expression<String>? id,
    Expression<String>? workspaceId,
    Expression<String>? dealId,
    Expression<String>? activityType,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (dealId != null) 'deal_id': dealId,
      if (activityType != null) 'activity_type': activityType,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DealActivitiesCompanion copyWith({
    Value<String>? id,
    Value<String>? workspaceId,
    Value<String>? dealId,
    Value<String>? activityType,
    Value<String>? note,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return DealActivitiesCompanion(
      id: id ?? this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      dealId: dealId ?? this.dealId,
      activityType: activityType ?? this.activityType,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (dealId.present) {
      map['deal_id'] = Variable<String>(dealId.value);
    }
    if (activityType.present) {
      map['activity_type'] = Variable<String>(activityType.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DealActivitiesCompanion(')
          ..write('id: $id, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('dealId: $dealId, ')
          ..write('activityType: $activityType, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DealPaymentsTable extends DealPayments
    with TableInfo<$DealPaymentsTable, DealPayment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DealPaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dealIdMeta = const VerificationMeta('dealId');
  @override
  late final GeneratedColumn<String> dealId = GeneratedColumn<String>(
    'deal_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountPaiseMeta = const VerificationMeta(
    'amountPaise',
  );
  @override
  late final GeneratedColumn<int> amountPaise = GeneratedColumn<int>(
    'amount_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paymentModeMeta = const VerificationMeta(
    'paymentMode',
  );
  @override
  late final GeneratedColumn<String> paymentMode = GeneratedColumn<String>(
    'payment_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paymentDateMeta = const VerificationMeta(
    'paymentDate',
  );
  @override
  late final GeneratedColumn<String> paymentDate = GeneratedColumn<String>(
    'payment_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _referenceNoteMeta = const VerificationMeta(
    'referenceNote',
  );
  @override
  late final GeneratedColumn<String> referenceNote = GeneratedColumn<String>(
    'reference_note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _receiptNumberMeta = const VerificationMeta(
    'receiptNumber',
  );
  @override
  late final GeneratedColumn<String> receiptNumber = GeneratedColumn<String>(
    'receipt_number',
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    workspaceId,
    dealId,
    amountPaise,
    paymentMode,
    paymentDate,
    referenceNote,
    receiptNumber,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deal_payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<DealPayment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('deal_id')) {
      context.handle(
        _dealIdMeta,
        dealId.isAcceptableOrUnknown(data['deal_id']!, _dealIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dealIdMeta);
    }
    if (data.containsKey('amount_paise')) {
      context.handle(
        _amountPaiseMeta,
        amountPaise.isAcceptableOrUnknown(
          data['amount_paise']!,
          _amountPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountPaiseMeta);
    }
    if (data.containsKey('payment_mode')) {
      context.handle(
        _paymentModeMeta,
        paymentMode.isAcceptableOrUnknown(
          data['payment_mode']!,
          _paymentModeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_paymentModeMeta);
    }
    if (data.containsKey('payment_date')) {
      context.handle(
        _paymentDateMeta,
        paymentDate.isAcceptableOrUnknown(
          data['payment_date']!,
          _paymentDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_paymentDateMeta);
    }
    if (data.containsKey('reference_note')) {
      context.handle(
        _referenceNoteMeta,
        referenceNote.isAcceptableOrUnknown(
          data['reference_note']!,
          _referenceNoteMeta,
        ),
      );
    }
    if (data.containsKey('receipt_number')) {
      context.handle(
        _receiptNumberMeta,
        receiptNumber.isAcceptableOrUnknown(
          data['receipt_number']!,
          _receiptNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_receiptNumberMeta);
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
  DealPayment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DealPayment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      dealId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deal_id'],
      )!,
      amountPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_paise'],
      )!,
      paymentMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_mode'],
      )!,
      paymentDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_date'],
      )!,
      referenceNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_note'],
      )!,
      receiptNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}receipt_number'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $DealPaymentsTable createAlias(String alias) {
    return $DealPaymentsTable(attachedDatabase, alias);
  }
}

class DealPayment extends DataClass implements Insertable<DealPayment> {
  final String id;
  final String workspaceId;
  final String dealId;
  final int amountPaise;
  final String paymentMode;
  final String paymentDate;
  final String referenceNote;
  final String receiptNumber;
  final DateTime createdAt;
  const DealPayment({
    required this.id,
    required this.workspaceId,
    required this.dealId,
    required this.amountPaise,
    required this.paymentMode,
    required this.paymentDate,
    required this.referenceNote,
    required this.receiptNumber,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['workspace_id'] = Variable<String>(workspaceId);
    map['deal_id'] = Variable<String>(dealId);
    map['amount_paise'] = Variable<int>(amountPaise);
    map['payment_mode'] = Variable<String>(paymentMode);
    map['payment_date'] = Variable<String>(paymentDate);
    map['reference_note'] = Variable<String>(referenceNote);
    map['receipt_number'] = Variable<String>(receiptNumber);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  DealPaymentsCompanion toCompanion(bool nullToAbsent) {
    return DealPaymentsCompanion(
      id: Value(id),
      workspaceId: Value(workspaceId),
      dealId: Value(dealId),
      amountPaise: Value(amountPaise),
      paymentMode: Value(paymentMode),
      paymentDate: Value(paymentDate),
      referenceNote: Value(referenceNote),
      receiptNumber: Value(receiptNumber),
      createdAt: Value(createdAt),
    );
  }

  factory DealPayment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DealPayment(
      id: serializer.fromJson<String>(json['id']),
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      dealId: serializer.fromJson<String>(json['dealId']),
      amountPaise: serializer.fromJson<int>(json['amountPaise']),
      paymentMode: serializer.fromJson<String>(json['paymentMode']),
      paymentDate: serializer.fromJson<String>(json['paymentDate']),
      referenceNote: serializer.fromJson<String>(json['referenceNote']),
      receiptNumber: serializer.fromJson<String>(json['receiptNumber']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'workspaceId': serializer.toJson<String>(workspaceId),
      'dealId': serializer.toJson<String>(dealId),
      'amountPaise': serializer.toJson<int>(amountPaise),
      'paymentMode': serializer.toJson<String>(paymentMode),
      'paymentDate': serializer.toJson<String>(paymentDate),
      'referenceNote': serializer.toJson<String>(referenceNote),
      'receiptNumber': serializer.toJson<String>(receiptNumber),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DealPayment copyWith({
    String? id,
    String? workspaceId,
    String? dealId,
    int? amountPaise,
    String? paymentMode,
    String? paymentDate,
    String? referenceNote,
    String? receiptNumber,
    DateTime? createdAt,
  }) => DealPayment(
    id: id ?? this.id,
    workspaceId: workspaceId ?? this.workspaceId,
    dealId: dealId ?? this.dealId,
    amountPaise: amountPaise ?? this.amountPaise,
    paymentMode: paymentMode ?? this.paymentMode,
    paymentDate: paymentDate ?? this.paymentDate,
    referenceNote: referenceNote ?? this.referenceNote,
    receiptNumber: receiptNumber ?? this.receiptNumber,
    createdAt: createdAt ?? this.createdAt,
  );
  DealPayment copyWithCompanion(DealPaymentsCompanion data) {
    return DealPayment(
      id: data.id.present ? data.id.value : this.id,
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      dealId: data.dealId.present ? data.dealId.value : this.dealId,
      amountPaise: data.amountPaise.present
          ? data.amountPaise.value
          : this.amountPaise,
      paymentMode: data.paymentMode.present
          ? data.paymentMode.value
          : this.paymentMode,
      paymentDate: data.paymentDate.present
          ? data.paymentDate.value
          : this.paymentDate,
      referenceNote: data.referenceNote.present
          ? data.referenceNote.value
          : this.referenceNote,
      receiptNumber: data.receiptNumber.present
          ? data.receiptNumber.value
          : this.receiptNumber,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DealPayment(')
          ..write('id: $id, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('dealId: $dealId, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('paymentMode: $paymentMode, ')
          ..write('paymentDate: $paymentDate, ')
          ..write('referenceNote: $referenceNote, ')
          ..write('receiptNumber: $receiptNumber, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    workspaceId,
    dealId,
    amountPaise,
    paymentMode,
    paymentDate,
    referenceNote,
    receiptNumber,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DealPayment &&
          other.id == this.id &&
          other.workspaceId == this.workspaceId &&
          other.dealId == this.dealId &&
          other.amountPaise == this.amountPaise &&
          other.paymentMode == this.paymentMode &&
          other.paymentDate == this.paymentDate &&
          other.referenceNote == this.referenceNote &&
          other.receiptNumber == this.receiptNumber &&
          other.createdAt == this.createdAt);
}

class DealPaymentsCompanion extends UpdateCompanion<DealPayment> {
  final Value<String> id;
  final Value<String> workspaceId;
  final Value<String> dealId;
  final Value<int> amountPaise;
  final Value<String> paymentMode;
  final Value<String> paymentDate;
  final Value<String> referenceNote;
  final Value<String> receiptNumber;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const DealPaymentsCompanion({
    this.id = const Value.absent(),
    this.workspaceId = const Value.absent(),
    this.dealId = const Value.absent(),
    this.amountPaise = const Value.absent(),
    this.paymentMode = const Value.absent(),
    this.paymentDate = const Value.absent(),
    this.referenceNote = const Value.absent(),
    this.receiptNumber = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DealPaymentsCompanion.insert({
    required String id,
    required String workspaceId,
    required String dealId,
    required int amountPaise,
    required String paymentMode,
    required String paymentDate,
    this.referenceNote = const Value.absent(),
    required String receiptNumber,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       workspaceId = Value(workspaceId),
       dealId = Value(dealId),
       amountPaise = Value(amountPaise),
       paymentMode = Value(paymentMode),
       paymentDate = Value(paymentDate),
       receiptNumber = Value(receiptNumber),
       createdAt = Value(createdAt);
  static Insertable<DealPayment> custom({
    Expression<String>? id,
    Expression<String>? workspaceId,
    Expression<String>? dealId,
    Expression<int>? amountPaise,
    Expression<String>? paymentMode,
    Expression<String>? paymentDate,
    Expression<String>? referenceNote,
    Expression<String>? receiptNumber,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (dealId != null) 'deal_id': dealId,
      if (amountPaise != null) 'amount_paise': amountPaise,
      if (paymentMode != null) 'payment_mode': paymentMode,
      if (paymentDate != null) 'payment_date': paymentDate,
      if (referenceNote != null) 'reference_note': referenceNote,
      if (receiptNumber != null) 'receipt_number': receiptNumber,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DealPaymentsCompanion copyWith({
    Value<String>? id,
    Value<String>? workspaceId,
    Value<String>? dealId,
    Value<int>? amountPaise,
    Value<String>? paymentMode,
    Value<String>? paymentDate,
    Value<String>? referenceNote,
    Value<String>? receiptNumber,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return DealPaymentsCompanion(
      id: id ?? this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      dealId: dealId ?? this.dealId,
      amountPaise: amountPaise ?? this.amountPaise,
      paymentMode: paymentMode ?? this.paymentMode,
      paymentDate: paymentDate ?? this.paymentDate,
      referenceNote: referenceNote ?? this.referenceNote,
      receiptNumber: receiptNumber ?? this.receiptNumber,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (dealId.present) {
      map['deal_id'] = Variable<String>(dealId.value);
    }
    if (amountPaise.present) {
      map['amount_paise'] = Variable<int>(amountPaise.value);
    }
    if (paymentMode.present) {
      map['payment_mode'] = Variable<String>(paymentMode.value);
    }
    if (paymentDate.present) {
      map['payment_date'] = Variable<String>(paymentDate.value);
    }
    if (referenceNote.present) {
      map['reference_note'] = Variable<String>(referenceNote.value);
    }
    if (receiptNumber.present) {
      map['receipt_number'] = Variable<String>(receiptNumber.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DealPaymentsCompanion(')
          ..write('id: $id, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('dealId: $dealId, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('paymentMode: $paymentMode, ')
          ..write('paymentDate: $paymentDate, ')
          ..write('referenceNote: $referenceNote, ')
          ..write('receiptNumber: $receiptNumber, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserPreferencesTable extends UserPreferences
    with TableInfo<$UserPreferencesTable, UserPreference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserPreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  @override
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('system'),
  );
  static const VerificationMeta _compactModeMeta = const VerificationMeta(
    'compactMode',
  );
  @override
  late final GeneratedColumn<bool> compactMode = GeneratedColumn<bool>(
    'compact_mode',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("compact_mode" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _remindersEnabledMeta = const VerificationMeta(
    'remindersEnabled',
  );
  @override
  late final GeneratedColumn<bool> remindersEnabled = GeneratedColumn<bool>(
    'reminders_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reminders_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _morningTimeMeta = const VerificationMeta(
    'morningTime',
  );
  @override
  late final GeneratedColumn<String> morningTime = GeneratedColumn<String>(
    'morning_time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('09:00'),
  );
  static const VerificationMeta _afternoonTimeMeta = const VerificationMeta(
    'afternoonTime',
  );
  @override
  late final GeneratedColumn<String> afternoonTime = GeneratedColumn<String>(
    'afternoon_time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('14:00'),
  );
  static const VerificationMeta _eveningTimeMeta = const VerificationMeta(
    'eveningTime',
  );
  @override
  late final GeneratedColumn<String> eveningTime = GeneratedColumn<String>(
    'evening_time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('18:00'),
  );
  static const VerificationMeta _morningEnabledMeta = const VerificationMeta(
    'morningEnabled',
  );
  @override
  late final GeneratedColumn<bool> morningEnabled = GeneratedColumn<bool>(
    'morning_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("morning_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _afternoonEnabledMeta = const VerificationMeta(
    'afternoonEnabled',
  );
  @override
  late final GeneratedColumn<bool> afternoonEnabled = GeneratedColumn<bool>(
    'afternoon_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("afternoon_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _eveningEnabledMeta = const VerificationMeta(
    'eveningEnabled',
  );
  @override
  late final GeneratedColumn<bool> eveningEnabled = GeneratedColumn<bool>(
    'evening_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("evening_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _onboardingCompletedMeta =
      const VerificationMeta('onboardingCompleted');
  @override
  late final GeneratedColumn<bool> onboardingCompleted = GeneratedColumn<bool>(
    'onboarding_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("onboarding_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    workspaceId,
    themeMode,
    compactMode,
    remindersEnabled,
    morningTime,
    afternoonTime,
    eveningTime,
    morningEnabled,
    afternoonEnabled,
    eveningEnabled,
    onboardingCompleted,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserPreference> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    }
    if (data.containsKey('compact_mode')) {
      context.handle(
        _compactModeMeta,
        compactMode.isAcceptableOrUnknown(
          data['compact_mode']!,
          _compactModeMeta,
        ),
      );
    }
    if (data.containsKey('reminders_enabled')) {
      context.handle(
        _remindersEnabledMeta,
        remindersEnabled.isAcceptableOrUnknown(
          data['reminders_enabled']!,
          _remindersEnabledMeta,
        ),
      );
    }
    if (data.containsKey('morning_time')) {
      context.handle(
        _morningTimeMeta,
        morningTime.isAcceptableOrUnknown(
          data['morning_time']!,
          _morningTimeMeta,
        ),
      );
    }
    if (data.containsKey('afternoon_time')) {
      context.handle(
        _afternoonTimeMeta,
        afternoonTime.isAcceptableOrUnknown(
          data['afternoon_time']!,
          _afternoonTimeMeta,
        ),
      );
    }
    if (data.containsKey('evening_time')) {
      context.handle(
        _eveningTimeMeta,
        eveningTime.isAcceptableOrUnknown(
          data['evening_time']!,
          _eveningTimeMeta,
        ),
      );
    }
    if (data.containsKey('morning_enabled')) {
      context.handle(
        _morningEnabledMeta,
        morningEnabled.isAcceptableOrUnknown(
          data['morning_enabled']!,
          _morningEnabledMeta,
        ),
      );
    }
    if (data.containsKey('afternoon_enabled')) {
      context.handle(
        _afternoonEnabledMeta,
        afternoonEnabled.isAcceptableOrUnknown(
          data['afternoon_enabled']!,
          _afternoonEnabledMeta,
        ),
      );
    }
    if (data.containsKey('evening_enabled')) {
      context.handle(
        _eveningEnabledMeta,
        eveningEnabled.isAcceptableOrUnknown(
          data['evening_enabled']!,
          _eveningEnabledMeta,
        ),
      );
    }
    if (data.containsKey('onboarding_completed')) {
      context.handle(
        _onboardingCompletedMeta,
        onboardingCompleted.isAcceptableOrUnknown(
          data['onboarding_completed']!,
          _onboardingCompletedMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  UserPreference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserPreference(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      )!,
      compactMode: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}compact_mode'],
      )!,
      remindersEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reminders_enabled'],
      )!,
      morningTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}morning_time'],
      )!,
      afternoonTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}afternoon_time'],
      )!,
      eveningTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}evening_time'],
      )!,
      morningEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}morning_enabled'],
      )!,
      afternoonEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}afternoon_enabled'],
      )!,
      eveningEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}evening_enabled'],
      )!,
      onboardingCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}onboarding_completed'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $UserPreferencesTable createAlias(String alias) {
    return $UserPreferencesTable(attachedDatabase, alias);
  }
}

class UserPreference extends DataClass implements Insertable<UserPreference> {
  final String userId;
  final String workspaceId;
  final String themeMode;
  final bool compactMode;
  final bool remindersEnabled;
  final String morningTime;
  final String afternoonTime;
  final String eveningTime;
  final bool morningEnabled;
  final bool afternoonEnabled;
  final bool eveningEnabled;
  final bool onboardingCompleted;
  final DateTime updatedAt;
  const UserPreference({
    required this.userId,
    required this.workspaceId,
    required this.themeMode,
    required this.compactMode,
    required this.remindersEnabled,
    required this.morningTime,
    required this.afternoonTime,
    required this.eveningTime,
    required this.morningEnabled,
    required this.afternoonEnabled,
    required this.eveningEnabled,
    required this.onboardingCompleted,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['workspace_id'] = Variable<String>(workspaceId);
    map['theme_mode'] = Variable<String>(themeMode);
    map['compact_mode'] = Variable<bool>(compactMode);
    map['reminders_enabled'] = Variable<bool>(remindersEnabled);
    map['morning_time'] = Variable<String>(morningTime);
    map['afternoon_time'] = Variable<String>(afternoonTime);
    map['evening_time'] = Variable<String>(eveningTime);
    map['morning_enabled'] = Variable<bool>(morningEnabled);
    map['afternoon_enabled'] = Variable<bool>(afternoonEnabled);
    map['evening_enabled'] = Variable<bool>(eveningEnabled);
    map['onboarding_completed'] = Variable<bool>(onboardingCompleted);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  UserPreferencesCompanion toCompanion(bool nullToAbsent) {
    return UserPreferencesCompanion(
      userId: Value(userId),
      workspaceId: Value(workspaceId),
      themeMode: Value(themeMode),
      compactMode: Value(compactMode),
      remindersEnabled: Value(remindersEnabled),
      morningTime: Value(morningTime),
      afternoonTime: Value(afternoonTime),
      eveningTime: Value(eveningTime),
      morningEnabled: Value(morningEnabled),
      afternoonEnabled: Value(afternoonEnabled),
      eveningEnabled: Value(eveningEnabled),
      onboardingCompleted: Value(onboardingCompleted),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserPreference.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserPreference(
      userId: serializer.fromJson<String>(json['userId']),
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      themeMode: serializer.fromJson<String>(json['themeMode']),
      compactMode: serializer.fromJson<bool>(json['compactMode']),
      remindersEnabled: serializer.fromJson<bool>(json['remindersEnabled']),
      morningTime: serializer.fromJson<String>(json['morningTime']),
      afternoonTime: serializer.fromJson<String>(json['afternoonTime']),
      eveningTime: serializer.fromJson<String>(json['eveningTime']),
      morningEnabled: serializer.fromJson<bool>(json['morningEnabled']),
      afternoonEnabled: serializer.fromJson<bool>(json['afternoonEnabled']),
      eveningEnabled: serializer.fromJson<bool>(json['eveningEnabled']),
      onboardingCompleted: serializer.fromJson<bool>(
        json['onboardingCompleted'],
      ),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'workspaceId': serializer.toJson<String>(workspaceId),
      'themeMode': serializer.toJson<String>(themeMode),
      'compactMode': serializer.toJson<bool>(compactMode),
      'remindersEnabled': serializer.toJson<bool>(remindersEnabled),
      'morningTime': serializer.toJson<String>(morningTime),
      'afternoonTime': serializer.toJson<String>(afternoonTime),
      'eveningTime': serializer.toJson<String>(eveningTime),
      'morningEnabled': serializer.toJson<bool>(morningEnabled),
      'afternoonEnabled': serializer.toJson<bool>(afternoonEnabled),
      'eveningEnabled': serializer.toJson<bool>(eveningEnabled),
      'onboardingCompleted': serializer.toJson<bool>(onboardingCompleted),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  UserPreference copyWith({
    String? userId,
    String? workspaceId,
    String? themeMode,
    bool? compactMode,
    bool? remindersEnabled,
    String? morningTime,
    String? afternoonTime,
    String? eveningTime,
    bool? morningEnabled,
    bool? afternoonEnabled,
    bool? eveningEnabled,
    bool? onboardingCompleted,
    DateTime? updatedAt,
  }) => UserPreference(
    userId: userId ?? this.userId,
    workspaceId: workspaceId ?? this.workspaceId,
    themeMode: themeMode ?? this.themeMode,
    compactMode: compactMode ?? this.compactMode,
    remindersEnabled: remindersEnabled ?? this.remindersEnabled,
    morningTime: morningTime ?? this.morningTime,
    afternoonTime: afternoonTime ?? this.afternoonTime,
    eveningTime: eveningTime ?? this.eveningTime,
    morningEnabled: morningEnabled ?? this.morningEnabled,
    afternoonEnabled: afternoonEnabled ?? this.afternoonEnabled,
    eveningEnabled: eveningEnabled ?? this.eveningEnabled,
    onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  UserPreference copyWithCompanion(UserPreferencesCompanion data) {
    return UserPreference(
      userId: data.userId.present ? data.userId.value : this.userId,
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      compactMode: data.compactMode.present
          ? data.compactMode.value
          : this.compactMode,
      remindersEnabled: data.remindersEnabled.present
          ? data.remindersEnabled.value
          : this.remindersEnabled,
      morningTime: data.morningTime.present
          ? data.morningTime.value
          : this.morningTime,
      afternoonTime: data.afternoonTime.present
          ? data.afternoonTime.value
          : this.afternoonTime,
      eveningTime: data.eveningTime.present
          ? data.eveningTime.value
          : this.eveningTime,
      morningEnabled: data.morningEnabled.present
          ? data.morningEnabled.value
          : this.morningEnabled,
      afternoonEnabled: data.afternoonEnabled.present
          ? data.afternoonEnabled.value
          : this.afternoonEnabled,
      eveningEnabled: data.eveningEnabled.present
          ? data.eveningEnabled.value
          : this.eveningEnabled,
      onboardingCompleted: data.onboardingCompleted.present
          ? data.onboardingCompleted.value
          : this.onboardingCompleted,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserPreference(')
          ..write('userId: $userId, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('themeMode: $themeMode, ')
          ..write('compactMode: $compactMode, ')
          ..write('remindersEnabled: $remindersEnabled, ')
          ..write('morningTime: $morningTime, ')
          ..write('afternoonTime: $afternoonTime, ')
          ..write('eveningTime: $eveningTime, ')
          ..write('morningEnabled: $morningEnabled, ')
          ..write('afternoonEnabled: $afternoonEnabled, ')
          ..write('eveningEnabled: $eveningEnabled, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    userId,
    workspaceId,
    themeMode,
    compactMode,
    remindersEnabled,
    morningTime,
    afternoonTime,
    eveningTime,
    morningEnabled,
    afternoonEnabled,
    eveningEnabled,
    onboardingCompleted,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserPreference &&
          other.userId == this.userId &&
          other.workspaceId == this.workspaceId &&
          other.themeMode == this.themeMode &&
          other.compactMode == this.compactMode &&
          other.remindersEnabled == this.remindersEnabled &&
          other.morningTime == this.morningTime &&
          other.afternoonTime == this.afternoonTime &&
          other.eveningTime == this.eveningTime &&
          other.morningEnabled == this.morningEnabled &&
          other.afternoonEnabled == this.afternoonEnabled &&
          other.eveningEnabled == this.eveningEnabled &&
          other.onboardingCompleted == this.onboardingCompleted &&
          other.updatedAt == this.updatedAt);
}

class UserPreferencesCompanion extends UpdateCompanion<UserPreference> {
  final Value<String> userId;
  final Value<String> workspaceId;
  final Value<String> themeMode;
  final Value<bool> compactMode;
  final Value<bool> remindersEnabled;
  final Value<String> morningTime;
  final Value<String> afternoonTime;
  final Value<String> eveningTime;
  final Value<bool> morningEnabled;
  final Value<bool> afternoonEnabled;
  final Value<bool> eveningEnabled;
  final Value<bool> onboardingCompleted;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const UserPreferencesCompanion({
    this.userId = const Value.absent(),
    this.workspaceId = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.compactMode = const Value.absent(),
    this.remindersEnabled = const Value.absent(),
    this.morningTime = const Value.absent(),
    this.afternoonTime = const Value.absent(),
    this.eveningTime = const Value.absent(),
    this.morningEnabled = const Value.absent(),
    this.afternoonEnabled = const Value.absent(),
    this.eveningEnabled = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserPreferencesCompanion.insert({
    required String userId,
    required String workspaceId,
    this.themeMode = const Value.absent(),
    this.compactMode = const Value.absent(),
    this.remindersEnabled = const Value.absent(),
    this.morningTime = const Value.absent(),
    this.afternoonTime = const Value.absent(),
    this.eveningTime = const Value.absent(),
    this.morningEnabled = const Value.absent(),
    this.afternoonEnabled = const Value.absent(),
    this.eveningEnabled = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       workspaceId = Value(workspaceId),
       updatedAt = Value(updatedAt);
  static Insertable<UserPreference> custom({
    Expression<String>? userId,
    Expression<String>? workspaceId,
    Expression<String>? themeMode,
    Expression<bool>? compactMode,
    Expression<bool>? remindersEnabled,
    Expression<String>? morningTime,
    Expression<String>? afternoonTime,
    Expression<String>? eveningTime,
    Expression<bool>? morningEnabled,
    Expression<bool>? afternoonEnabled,
    Expression<bool>? eveningEnabled,
    Expression<bool>? onboardingCompleted,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (themeMode != null) 'theme_mode': themeMode,
      if (compactMode != null) 'compact_mode': compactMode,
      if (remindersEnabled != null) 'reminders_enabled': remindersEnabled,
      if (morningTime != null) 'morning_time': morningTime,
      if (afternoonTime != null) 'afternoon_time': afternoonTime,
      if (eveningTime != null) 'evening_time': eveningTime,
      if (morningEnabled != null) 'morning_enabled': morningEnabled,
      if (afternoonEnabled != null) 'afternoon_enabled': afternoonEnabled,
      if (eveningEnabled != null) 'evening_enabled': eveningEnabled,
      if (onboardingCompleted != null)
        'onboarding_completed': onboardingCompleted,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserPreferencesCompanion copyWith({
    Value<String>? userId,
    Value<String>? workspaceId,
    Value<String>? themeMode,
    Value<bool>? compactMode,
    Value<bool>? remindersEnabled,
    Value<String>? morningTime,
    Value<String>? afternoonTime,
    Value<String>? eveningTime,
    Value<bool>? morningEnabled,
    Value<bool>? afternoonEnabled,
    Value<bool>? eveningEnabled,
    Value<bool>? onboardingCompleted,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return UserPreferencesCompanion(
      userId: userId ?? this.userId,
      workspaceId: workspaceId ?? this.workspaceId,
      themeMode: themeMode ?? this.themeMode,
      compactMode: compactMode ?? this.compactMode,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      morningTime: morningTime ?? this.morningTime,
      afternoonTime: afternoonTime ?? this.afternoonTime,
      eveningTime: eveningTime ?? this.eveningTime,
      morningEnabled: morningEnabled ?? this.morningEnabled,
      afternoonEnabled: afternoonEnabled ?? this.afternoonEnabled,
      eveningEnabled: eveningEnabled ?? this.eveningEnabled,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (compactMode.present) {
      map['compact_mode'] = Variable<bool>(compactMode.value);
    }
    if (remindersEnabled.present) {
      map['reminders_enabled'] = Variable<bool>(remindersEnabled.value);
    }
    if (morningTime.present) {
      map['morning_time'] = Variable<String>(morningTime.value);
    }
    if (afternoonTime.present) {
      map['afternoon_time'] = Variable<String>(afternoonTime.value);
    }
    if (eveningTime.present) {
      map['evening_time'] = Variable<String>(eveningTime.value);
    }
    if (morningEnabled.present) {
      map['morning_enabled'] = Variable<bool>(morningEnabled.value);
    }
    if (afternoonEnabled.present) {
      map['afternoon_enabled'] = Variable<bool>(afternoonEnabled.value);
    }
    if (eveningEnabled.present) {
      map['evening_enabled'] = Variable<bool>(eveningEnabled.value);
    }
    if (onboardingCompleted.present) {
      map['onboarding_completed'] = Variable<bool>(onboardingCompleted.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserPreferencesCompanion(')
          ..write('userId: $userId, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('themeMode: $themeMode, ')
          ..write('compactMode: $compactMode, ')
          ..write('remindersEnabled: $remindersEnabled, ')
          ..write('morningTime: $morningTime, ')
          ..write('afternoonTime: $afternoonTime, ')
          ..write('eveningTime: $eveningTime, ')
          ..write('morningEnabled: $morningEnabled, ')
          ..write('afternoonEnabled: $afternoonEnabled, ')
          ..write('eveningEnabled: $eveningEnabled, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncOutboxTable extends SyncOutbox
    with TableInfo<$SyncOutboxTable, SyncOutboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncOutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operationTypeMeta = const VerificationMeta(
    'operationType',
  );
  @override
  late final GeneratedColumn<String> operationType = GeneratedColumn<String>(
    'operation_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityTableMeta = const VerificationMeta(
    'entityTable',
  );
  @override
  late final GeneratedColumn<String> entityTable = GeneratedColumn<String>(
    'entity_table',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _retryCountMeta = const VerificationMeta(
    'retryCount',
  );
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
    'retry_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    workspaceId,
    operationType,
    entityTable,
    entityId,
    payloadJson,
    createdAt,
    retryCount,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncOutboxData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('operation_type')) {
      context.handle(
        _operationTypeMeta,
        operationType.isAcceptableOrUnknown(
          data['operation_type']!,
          _operationTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationTypeMeta);
    }
    if (data.containsKey('entity_table')) {
      context.handle(
        _entityTableMeta,
        entityTable.isAcceptableOrUnknown(
          data['entity_table']!,
          _entityTableMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_entityTableMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('retry_count')) {
      context.handle(
        _retryCountMeta,
        retryCount.isAcceptableOrUnknown(data['retry_count']!, _retryCountMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncOutboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncOutboxData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      operationType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_type'],
      )!,
      entityTable: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_table'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      retryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}retry_count'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $SyncOutboxTable createAlias(String alias) {
    return $SyncOutboxTable(attachedDatabase, alias);
  }
}

class SyncOutboxData extends DataClass implements Insertable<SyncOutboxData> {
  final String id;
  final String workspaceId;
  final String operationType;
  final String entityTable;
  final String entityId;
  final String payloadJson;
  final DateTime createdAt;
  final int retryCount;
  final String? lastError;
  const SyncOutboxData({
    required this.id,
    required this.workspaceId,
    required this.operationType,
    required this.entityTable,
    required this.entityId,
    required this.payloadJson,
    required this.createdAt,
    required this.retryCount,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['workspace_id'] = Variable<String>(workspaceId);
    map['operation_type'] = Variable<String>(operationType);
    map['entity_table'] = Variable<String>(entityTable);
    map['entity_id'] = Variable<String>(entityId);
    map['payload_json'] = Variable<String>(payloadJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['retry_count'] = Variable<int>(retryCount);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  SyncOutboxCompanion toCompanion(bool nullToAbsent) {
    return SyncOutboxCompanion(
      id: Value(id),
      workspaceId: Value(workspaceId),
      operationType: Value(operationType),
      entityTable: Value(entityTable),
      entityId: Value(entityId),
      payloadJson: Value(payloadJson),
      createdAt: Value(createdAt),
      retryCount: Value(retryCount),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory SyncOutboxData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncOutboxData(
      id: serializer.fromJson<String>(json['id']),
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      operationType: serializer.fromJson<String>(json['operationType']),
      entityTable: serializer.fromJson<String>(json['entityTable']),
      entityId: serializer.fromJson<String>(json['entityId']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'workspaceId': serializer.toJson<String>(workspaceId),
      'operationType': serializer.toJson<String>(operationType),
      'entityTable': serializer.toJson<String>(entityTable),
      'entityId': serializer.toJson<String>(entityId),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'retryCount': serializer.toJson<int>(retryCount),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  SyncOutboxData copyWith({
    String? id,
    String? workspaceId,
    String? operationType,
    String? entityTable,
    String? entityId,
    String? payloadJson,
    DateTime? createdAt,
    int? retryCount,
    Value<String?> lastError = const Value.absent(),
  }) => SyncOutboxData(
    id: id ?? this.id,
    workspaceId: workspaceId ?? this.workspaceId,
    operationType: operationType ?? this.operationType,
    entityTable: entityTable ?? this.entityTable,
    entityId: entityId ?? this.entityId,
    payloadJson: payloadJson ?? this.payloadJson,
    createdAt: createdAt ?? this.createdAt,
    retryCount: retryCount ?? this.retryCount,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  SyncOutboxData copyWithCompanion(SyncOutboxCompanion data) {
    return SyncOutboxData(
      id: data.id.present ? data.id.value : this.id,
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      operationType: data.operationType.present
          ? data.operationType.value
          : this.operationType,
      entityTable: data.entityTable.present
          ? data.entityTable.value
          : this.entityTable,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      retryCount: data.retryCount.present
          ? data.retryCount.value
          : this.retryCount,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxData(')
          ..write('id: $id, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('operationType: $operationType, ')
          ..write('entityTable: $entityTable, ')
          ..write('entityId: $entityId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('retryCount: $retryCount, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    workspaceId,
    operationType,
    entityTable,
    entityId,
    payloadJson,
    createdAt,
    retryCount,
    lastError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncOutboxData &&
          other.id == this.id &&
          other.workspaceId == this.workspaceId &&
          other.operationType == this.operationType &&
          other.entityTable == this.entityTable &&
          other.entityId == this.entityId &&
          other.payloadJson == this.payloadJson &&
          other.createdAt == this.createdAt &&
          other.retryCount == this.retryCount &&
          other.lastError == this.lastError);
}

class SyncOutboxCompanion extends UpdateCompanion<SyncOutboxData> {
  final Value<String> id;
  final Value<String> workspaceId;
  final Value<String> operationType;
  final Value<String> entityTable;
  final Value<String> entityId;
  final Value<String> payloadJson;
  final Value<DateTime> createdAt;
  final Value<int> retryCount;
  final Value<String?> lastError;
  final Value<int> rowid;
  const SyncOutboxCompanion({
    this.id = const Value.absent(),
    this.workspaceId = const Value.absent(),
    this.operationType = const Value.absent(),
    this.entityTable = const Value.absent(),
    this.entityId = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncOutboxCompanion.insert({
    required String id,
    required String workspaceId,
    required String operationType,
    required String entityTable,
    required String entityId,
    required String payloadJson,
    required DateTime createdAt,
    this.retryCount = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       workspaceId = Value(workspaceId),
       operationType = Value(operationType),
       entityTable = Value(entityTable),
       entityId = Value(entityId),
       payloadJson = Value(payloadJson),
       createdAt = Value(createdAt);
  static Insertable<SyncOutboxData> custom({
    Expression<String>? id,
    Expression<String>? workspaceId,
    Expression<String>? operationType,
    Expression<String>? entityTable,
    Expression<String>? entityId,
    Expression<String>? payloadJson,
    Expression<DateTime>? createdAt,
    Expression<int>? retryCount,
    Expression<String>? lastError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (operationType != null) 'operation_type': operationType,
      if (entityTable != null) 'entity_table': entityTable,
      if (entityId != null) 'entity_id': entityId,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (createdAt != null) 'created_at': createdAt,
      if (retryCount != null) 'retry_count': retryCount,
      if (lastError != null) 'last_error': lastError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncOutboxCompanion copyWith({
    Value<String>? id,
    Value<String>? workspaceId,
    Value<String>? operationType,
    Value<String>? entityTable,
    Value<String>? entityId,
    Value<String>? payloadJson,
    Value<DateTime>? createdAt,
    Value<int>? retryCount,
    Value<String?>? lastError,
    Value<int>? rowid,
  }) {
    return SyncOutboxCompanion(
      id: id ?? this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      operationType: operationType ?? this.operationType,
      entityTable: entityTable ?? this.entityTable,
      entityId: entityId ?? this.entityId,
      payloadJson: payloadJson ?? this.payloadJson,
      createdAt: createdAt ?? this.createdAt,
      retryCount: retryCount ?? this.retryCount,
      lastError: lastError ?? this.lastError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (operationType.present) {
      map['operation_type'] = Variable<String>(operationType.value);
    }
    if (entityTable.present) {
      map['entity_table'] = Variable<String>(entityTable.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxCompanion(')
          ..write('id: $id, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('operationType: $operationType, ')
          ..write('entityTable: $entityTable, ')
          ..write('entityId: $entityId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('retryCount: $retryCount, ')
          ..write('lastError: $lastError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $WorkspacesTable workspaces = $WorkspacesTable(this);
  late final $ClientsTable clients = $ClientsTable(this);
  late final $DealsTable deals = $DealsTable(this);
  late final $DealActivitiesTable dealActivities = $DealActivitiesTable(this);
  late final $DealPaymentsTable dealPayments = $DealPaymentsTable(this);
  late final $UserPreferencesTable userPreferences = $UserPreferencesTable(
    this,
  );
  late final $SyncOutboxTable syncOutbox = $SyncOutboxTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    workspaces,
    clients,
    deals,
    dealActivities,
    dealPayments,
    userPreferences,
    syncOutbox,
  ];
}

typedef $$WorkspacesTableCreateCompanionBuilder =
    WorkspacesCompanion Function({
      required String id,
      Value<String> companyName,
      Value<String> businessPhone,
      Value<String> businessAddress,
      Value<String> gstin,
      Value<String> bankUpiDetails,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$WorkspacesTableUpdateCompanionBuilder =
    WorkspacesCompanion Function({
      Value<String> id,
      Value<String> companyName,
      Value<String> businessPhone,
      Value<String> businessAddress,
      Value<String> gstin,
      Value<String> bankUpiDetails,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$WorkspacesTableFilterComposer
    extends Composer<_$AppDatabase, $WorkspacesTable> {
  $$WorkspacesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get companyName => $composableBuilder(
    column: $table.companyName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get businessPhone => $composableBuilder(
    column: $table.businessPhone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get businessAddress => $composableBuilder(
    column: $table.businessAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gstin => $composableBuilder(
    column: $table.gstin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bankUpiDetails => $composableBuilder(
    column: $table.bankUpiDetails,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WorkspacesTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkspacesTable> {
  $$WorkspacesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get companyName => $composableBuilder(
    column: $table.companyName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get businessPhone => $composableBuilder(
    column: $table.businessPhone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get businessAddress => $composableBuilder(
    column: $table.businessAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gstin => $composableBuilder(
    column: $table.gstin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bankUpiDetails => $composableBuilder(
    column: $table.bankUpiDetails,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkspacesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkspacesTable> {
  $$WorkspacesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get companyName => $composableBuilder(
    column: $table.companyName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get businessPhone => $composableBuilder(
    column: $table.businessPhone,
    builder: (column) => column,
  );

  GeneratedColumn<String> get businessAddress => $composableBuilder(
    column: $table.businessAddress,
    builder: (column) => column,
  );

  GeneratedColumn<String> get gstin =>
      $composableBuilder(column: $table.gstin, builder: (column) => column);

  GeneratedColumn<String> get bankUpiDetails => $composableBuilder(
    column: $table.bankUpiDetails,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$WorkspacesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkspacesTable,
          Workspace,
          $$WorkspacesTableFilterComposer,
          $$WorkspacesTableOrderingComposer,
          $$WorkspacesTableAnnotationComposer,
          $$WorkspacesTableCreateCompanionBuilder,
          $$WorkspacesTableUpdateCompanionBuilder,
          (
            Workspace,
            BaseReferences<_$AppDatabase, $WorkspacesTable, Workspace>,
          ),
          Workspace,
          PrefetchHooks Function()
        > {
  $$WorkspacesTableTableManager(_$AppDatabase db, $WorkspacesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkspacesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkspacesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkspacesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> companyName = const Value.absent(),
                Value<String> businessPhone = const Value.absent(),
                Value<String> businessAddress = const Value.absent(),
                Value<String> gstin = const Value.absent(),
                Value<String> bankUpiDetails = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkspacesCompanion(
                id: id,
                companyName: companyName,
                businessPhone: businessPhone,
                businessAddress: businessAddress,
                gstin: gstin,
                bankUpiDetails: bankUpiDetails,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String> companyName = const Value.absent(),
                Value<String> businessPhone = const Value.absent(),
                Value<String> businessAddress = const Value.absent(),
                Value<String> gstin = const Value.absent(),
                Value<String> bankUpiDetails = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => WorkspacesCompanion.insert(
                id: id,
                companyName: companyName,
                businessPhone: businessPhone,
                businessAddress: businessAddress,
                gstin: gstin,
                bankUpiDetails: bankUpiDetails,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkspacesTable, Workspace>(table),
                  BaseReferences<_$AppDatabase, $WorkspacesTable, Workspace>(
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

typedef $$WorkspacesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkspacesTable,
      Workspace,
      $$WorkspacesTableFilterComposer,
      $$WorkspacesTableOrderingComposer,
      $$WorkspacesTableAnnotationComposer,
      $$WorkspacesTableCreateCompanionBuilder,
      $$WorkspacesTableUpdateCompanionBuilder,
      (Workspace, BaseReferences<_$AppDatabase, $WorkspacesTable, Workspace>),
      Workspace,
      PrefetchHooks Function()
    >;
typedef $$ClientsTableCreateCompanionBuilder =
    ClientsCompanion Function({
      required String id,
      required String workspaceId,
      required String name,
      required String phone,
      Value<String> locality,
      Value<String> companyName,
      Value<String> gstin,
      Value<bool> isDeleted,
      Value<DateTime?> deletedAt,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ClientsTableUpdateCompanionBuilder =
    ClientsCompanion Function({
      Value<String> id,
      Value<String> workspaceId,
      Value<String> name,
      Value<String> phone,
      Value<String> locality,
      Value<String> companyName,
      Value<String> gstin,
      Value<bool> isDeleted,
      Value<DateTime?> deletedAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ClientsTableFilterComposer
    extends Composer<_$AppDatabase, $ClientsTable> {
  $$ClientsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locality => $composableBuilder(
    column: $table.locality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get companyName => $composableBuilder(
    column: $table.companyName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gstin => $composableBuilder(
    column: $table.gstin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ClientsTableOrderingComposer
    extends Composer<_$AppDatabase, $ClientsTable> {
  $$ClientsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locality => $composableBuilder(
    column: $table.locality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get companyName => $composableBuilder(
    column: $table.companyName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gstin => $composableBuilder(
    column: $table.gstin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ClientsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ClientsTable> {
  $$ClientsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get locality =>
      $composableBuilder(column: $table.locality, builder: (column) => column);

  GeneratedColumn<String> get companyName => $composableBuilder(
    column: $table.companyName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get gstin =>
      $composableBuilder(column: $table.gstin, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ClientsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ClientsTable,
          Client,
          $$ClientsTableFilterComposer,
          $$ClientsTableOrderingComposer,
          $$ClientsTableAnnotationComposer,
          $$ClientsTableCreateCompanionBuilder,
          $$ClientsTableUpdateCompanionBuilder,
          (Client, BaseReferences<_$AppDatabase, $ClientsTable, Client>),
          Client,
          PrefetchHooks Function()
        > {
  $$ClientsTableTableManager(_$AppDatabase db, $ClientsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClientsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClientsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClientsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> workspaceId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> phone = const Value.absent(),
                Value<String> locality = const Value.absent(),
                Value<String> companyName = const Value.absent(),
                Value<String> gstin = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClientsCompanion(
                id: id,
                workspaceId: workspaceId,
                name: name,
                phone: phone,
                locality: locality,
                companyName: companyName,
                gstin: gstin,
                isDeleted: isDeleted,
                deletedAt: deletedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String workspaceId,
                required String name,
                required String phone,
                Value<String> locality = const Value.absent(),
                Value<String> companyName = const Value.absent(),
                Value<String> gstin = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ClientsCompanion.insert(
                id: id,
                workspaceId: workspaceId,
                name: name,
                phone: phone,
                locality: locality,
                companyName: companyName,
                gstin: gstin,
                isDeleted: isDeleted,
                deletedAt: deletedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ClientsTable, Client>(table),
                  BaseReferences<_$AppDatabase, $ClientsTable, Client>(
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

typedef $$ClientsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ClientsTable,
      Client,
      $$ClientsTableFilterComposer,
      $$ClientsTableOrderingComposer,
      $$ClientsTableAnnotationComposer,
      $$ClientsTableCreateCompanionBuilder,
      $$ClientsTableUpdateCompanionBuilder,
      (Client, BaseReferences<_$AppDatabase, $ClientsTable, Client>),
      Client,
      PrefetchHooks Function()
    >;
typedef $$DealsTableCreateCompanionBuilder =
    DealsCompanion Function({
      required String id,
      required String workspaceId,
      required String clientId,
      required String workTitle,
      Value<String> stage,
      Value<int> quotedAmountPaise,
      Value<int> confirmedAmountPaise,
      Value<bool> amountLocked,
      Value<int> receivedAmountPaise,
      Value<String> externalQuoteRef,
      Value<String> notes,
      Value<String> lostReason,
      Value<String?> nextFollowupDate,
      Value<String?> reminderTime,
      Value<bool> isDeleted,
      Value<DateTime?> deletedAt,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$DealsTableUpdateCompanionBuilder =
    DealsCompanion Function({
      Value<String> id,
      Value<String> workspaceId,
      Value<String> clientId,
      Value<String> workTitle,
      Value<String> stage,
      Value<int> quotedAmountPaise,
      Value<int> confirmedAmountPaise,
      Value<bool> amountLocked,
      Value<int> receivedAmountPaise,
      Value<String> externalQuoteRef,
      Value<String> notes,
      Value<String> lostReason,
      Value<String?> nextFollowupDate,
      Value<String?> reminderTime,
      Value<bool> isDeleted,
      Value<DateTime?> deletedAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$DealsTableFilterComposer extends Composer<_$AppDatabase, $DealsTable> {
  $$DealsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clientId => $composableBuilder(
    column: $table.clientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workTitle => $composableBuilder(
    column: $table.workTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quotedAmountPaise => $composableBuilder(
    column: $table.quotedAmountPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get confirmedAmountPaise => $composableBuilder(
    column: $table.confirmedAmountPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get amountLocked => $composableBuilder(
    column: $table.amountLocked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get receivedAmountPaise => $composableBuilder(
    column: $table.receivedAmountPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get externalQuoteRef => $composableBuilder(
    column: $table.externalQuoteRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lostReason => $composableBuilder(
    column: $table.lostReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nextFollowupDate => $composableBuilder(
    column: $table.nextFollowupDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reminderTime => $composableBuilder(
    column: $table.reminderTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DealsTableOrderingComposer
    extends Composer<_$AppDatabase, $DealsTable> {
  $$DealsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clientId => $composableBuilder(
    column: $table.clientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workTitle => $composableBuilder(
    column: $table.workTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quotedAmountPaise => $composableBuilder(
    column: $table.quotedAmountPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get confirmedAmountPaise => $composableBuilder(
    column: $table.confirmedAmountPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get amountLocked => $composableBuilder(
    column: $table.amountLocked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get receivedAmountPaise => $composableBuilder(
    column: $table.receivedAmountPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get externalQuoteRef => $composableBuilder(
    column: $table.externalQuoteRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lostReason => $composableBuilder(
    column: $table.lostReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nextFollowupDate => $composableBuilder(
    column: $table.nextFollowupDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminderTime => $composableBuilder(
    column: $table.reminderTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DealsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DealsTable> {
  $$DealsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get clientId =>
      $composableBuilder(column: $table.clientId, builder: (column) => column);

  GeneratedColumn<String> get workTitle =>
      $composableBuilder(column: $table.workTitle, builder: (column) => column);

  GeneratedColumn<String> get stage =>
      $composableBuilder(column: $table.stage, builder: (column) => column);

  GeneratedColumn<int> get quotedAmountPaise => $composableBuilder(
    column: $table.quotedAmountPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get confirmedAmountPaise => $composableBuilder(
    column: $table.confirmedAmountPaise,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get amountLocked => $composableBuilder(
    column: $table.amountLocked,
    builder: (column) => column,
  );

  GeneratedColumn<int> get receivedAmountPaise => $composableBuilder(
    column: $table.receivedAmountPaise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get externalQuoteRef => $composableBuilder(
    column: $table.externalQuoteRef,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get lostReason => $composableBuilder(
    column: $table.lostReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nextFollowupDate => $composableBuilder(
    column: $table.nextFollowupDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reminderTime => $composableBuilder(
    column: $table.reminderTime,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DealsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DealsTable,
          Deal,
          $$DealsTableFilterComposer,
          $$DealsTableOrderingComposer,
          $$DealsTableAnnotationComposer,
          $$DealsTableCreateCompanionBuilder,
          $$DealsTableUpdateCompanionBuilder,
          (Deal, BaseReferences<_$AppDatabase, $DealsTable, Deal>),
          Deal,
          PrefetchHooks Function()
        > {
  $$DealsTableTableManager(_$AppDatabase db, $DealsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DealsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DealsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DealsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> workspaceId = const Value.absent(),
                Value<String> clientId = const Value.absent(),
                Value<String> workTitle = const Value.absent(),
                Value<String> stage = const Value.absent(),
                Value<int> quotedAmountPaise = const Value.absent(),
                Value<int> confirmedAmountPaise = const Value.absent(),
                Value<bool> amountLocked = const Value.absent(),
                Value<int> receivedAmountPaise = const Value.absent(),
                Value<String> externalQuoteRef = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> lostReason = const Value.absent(),
                Value<String?> nextFollowupDate = const Value.absent(),
                Value<String?> reminderTime = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DealsCompanion(
                id: id,
                workspaceId: workspaceId,
                clientId: clientId,
                workTitle: workTitle,
                stage: stage,
                quotedAmountPaise: quotedAmountPaise,
                confirmedAmountPaise: confirmedAmountPaise,
                amountLocked: amountLocked,
                receivedAmountPaise: receivedAmountPaise,
                externalQuoteRef: externalQuoteRef,
                notes: notes,
                lostReason: lostReason,
                nextFollowupDate: nextFollowupDate,
                reminderTime: reminderTime,
                isDeleted: isDeleted,
                deletedAt: deletedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String workspaceId,
                required String clientId,
                required String workTitle,
                Value<String> stage = const Value.absent(),
                Value<int> quotedAmountPaise = const Value.absent(),
                Value<int> confirmedAmountPaise = const Value.absent(),
                Value<bool> amountLocked = const Value.absent(),
                Value<int> receivedAmountPaise = const Value.absent(),
                Value<String> externalQuoteRef = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> lostReason = const Value.absent(),
                Value<String?> nextFollowupDate = const Value.absent(),
                Value<String?> reminderTime = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => DealsCompanion.insert(
                id: id,
                workspaceId: workspaceId,
                clientId: clientId,
                workTitle: workTitle,
                stage: stage,
                quotedAmountPaise: quotedAmountPaise,
                confirmedAmountPaise: confirmedAmountPaise,
                amountLocked: amountLocked,
                receivedAmountPaise: receivedAmountPaise,
                externalQuoteRef: externalQuoteRef,
                notes: notes,
                lostReason: lostReason,
                nextFollowupDate: nextFollowupDate,
                reminderTime: reminderTime,
                isDeleted: isDeleted,
                deletedAt: deletedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DealsTable, Deal>(table),
                  BaseReferences<_$AppDatabase, $DealsTable, Deal>(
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

typedef $$DealsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DealsTable,
      Deal,
      $$DealsTableFilterComposer,
      $$DealsTableOrderingComposer,
      $$DealsTableAnnotationComposer,
      $$DealsTableCreateCompanionBuilder,
      $$DealsTableUpdateCompanionBuilder,
      (Deal, BaseReferences<_$AppDatabase, $DealsTable, Deal>),
      Deal,
      PrefetchHooks Function()
    >;
typedef $$DealActivitiesTableCreateCompanionBuilder =
    DealActivitiesCompanion Function({
      required String id,
      required String workspaceId,
      required String dealId,
      required String activityType,
      required String note,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$DealActivitiesTableUpdateCompanionBuilder =
    DealActivitiesCompanion Function({
      Value<String> id,
      Value<String> workspaceId,
      Value<String> dealId,
      Value<String> activityType,
      Value<String> note,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$DealActivitiesTableFilterComposer
    extends Composer<_$AppDatabase, $DealActivitiesTable> {
  $$DealActivitiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dealId => $composableBuilder(
    column: $table.dealId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activityType => $composableBuilder(
    column: $table.activityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DealActivitiesTableOrderingComposer
    extends Composer<_$AppDatabase, $DealActivitiesTable> {
  $$DealActivitiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dealId => $composableBuilder(
    column: $table.dealId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityType => $composableBuilder(
    column: $table.activityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DealActivitiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DealActivitiesTable> {
  $$DealActivitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dealId =>
      $composableBuilder(column: $table.dealId, builder: (column) => column);

  GeneratedColumn<String> get activityType => $composableBuilder(
    column: $table.activityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$DealActivitiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DealActivitiesTable,
          DealActivity,
          $$DealActivitiesTableFilterComposer,
          $$DealActivitiesTableOrderingComposer,
          $$DealActivitiesTableAnnotationComposer,
          $$DealActivitiesTableCreateCompanionBuilder,
          $$DealActivitiesTableUpdateCompanionBuilder,
          (
            DealActivity,
            BaseReferences<_$AppDatabase, $DealActivitiesTable, DealActivity>,
          ),
          DealActivity,
          PrefetchHooks Function()
        > {
  $$DealActivitiesTableTableManager(
    _$AppDatabase db,
    $DealActivitiesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DealActivitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DealActivitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DealActivitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> workspaceId = const Value.absent(),
                Value<String> dealId = const Value.absent(),
                Value<String> activityType = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DealActivitiesCompanion(
                id: id,
                workspaceId: workspaceId,
                dealId: dealId,
                activityType: activityType,
                note: note,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String workspaceId,
                required String dealId,
                required String activityType,
                required String note,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => DealActivitiesCompanion.insert(
                id: id,
                workspaceId: workspaceId,
                dealId: dealId,
                activityType: activityType,
                note: note,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DealActivitiesTable, DealActivity>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DealActivitiesTable,
                    DealActivity
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DealActivitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DealActivitiesTable,
      DealActivity,
      $$DealActivitiesTableFilterComposer,
      $$DealActivitiesTableOrderingComposer,
      $$DealActivitiesTableAnnotationComposer,
      $$DealActivitiesTableCreateCompanionBuilder,
      $$DealActivitiesTableUpdateCompanionBuilder,
      (
        DealActivity,
        BaseReferences<_$AppDatabase, $DealActivitiesTable, DealActivity>,
      ),
      DealActivity,
      PrefetchHooks Function()
    >;
typedef $$DealPaymentsTableCreateCompanionBuilder =
    DealPaymentsCompanion Function({
      required String id,
      required String workspaceId,
      required String dealId,
      required int amountPaise,
      required String paymentMode,
      required String paymentDate,
      Value<String> referenceNote,
      required String receiptNumber,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$DealPaymentsTableUpdateCompanionBuilder =
    DealPaymentsCompanion Function({
      Value<String> id,
      Value<String> workspaceId,
      Value<String> dealId,
      Value<int> amountPaise,
      Value<String> paymentMode,
      Value<String> paymentDate,
      Value<String> referenceNote,
      Value<String> receiptNumber,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$DealPaymentsTableFilterComposer
    extends Composer<_$AppDatabase, $DealPaymentsTable> {
  $$DealPaymentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dealId => $composableBuilder(
    column: $table.dealId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentMode => $composableBuilder(
    column: $table.paymentMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentDate => $composableBuilder(
    column: $table.paymentDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceNote => $composableBuilder(
    column: $table.referenceNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get receiptNumber => $composableBuilder(
    column: $table.receiptNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DealPaymentsTableOrderingComposer
    extends Composer<_$AppDatabase, $DealPaymentsTable> {
  $$DealPaymentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dealId => $composableBuilder(
    column: $table.dealId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentMode => $composableBuilder(
    column: $table.paymentMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentDate => $composableBuilder(
    column: $table.paymentDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceNote => $composableBuilder(
    column: $table.referenceNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get receiptNumber => $composableBuilder(
    column: $table.receiptNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DealPaymentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DealPaymentsTable> {
  $$DealPaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dealId =>
      $composableBuilder(column: $table.dealId, builder: (column) => column);

  GeneratedColumn<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paymentMode => $composableBuilder(
    column: $table.paymentMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paymentDate => $composableBuilder(
    column: $table.paymentDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get referenceNote => $composableBuilder(
    column: $table.referenceNote,
    builder: (column) => column,
  );

  GeneratedColumn<String> get receiptNumber => $composableBuilder(
    column: $table.receiptNumber,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$DealPaymentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DealPaymentsTable,
          DealPayment,
          $$DealPaymentsTableFilterComposer,
          $$DealPaymentsTableOrderingComposer,
          $$DealPaymentsTableAnnotationComposer,
          $$DealPaymentsTableCreateCompanionBuilder,
          $$DealPaymentsTableUpdateCompanionBuilder,
          (
            DealPayment,
            BaseReferences<_$AppDatabase, $DealPaymentsTable, DealPayment>,
          ),
          DealPayment,
          PrefetchHooks Function()
        > {
  $$DealPaymentsTableTableManager(_$AppDatabase db, $DealPaymentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DealPaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DealPaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DealPaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> workspaceId = const Value.absent(),
                Value<String> dealId = const Value.absent(),
                Value<int> amountPaise = const Value.absent(),
                Value<String> paymentMode = const Value.absent(),
                Value<String> paymentDate = const Value.absent(),
                Value<String> referenceNote = const Value.absent(),
                Value<String> receiptNumber = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DealPaymentsCompanion(
                id: id,
                workspaceId: workspaceId,
                dealId: dealId,
                amountPaise: amountPaise,
                paymentMode: paymentMode,
                paymentDate: paymentDate,
                referenceNote: referenceNote,
                receiptNumber: receiptNumber,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String workspaceId,
                required String dealId,
                required int amountPaise,
                required String paymentMode,
                required String paymentDate,
                Value<String> referenceNote = const Value.absent(),
                required String receiptNumber,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => DealPaymentsCompanion.insert(
                id: id,
                workspaceId: workspaceId,
                dealId: dealId,
                amountPaise: amountPaise,
                paymentMode: paymentMode,
                paymentDate: paymentDate,
                referenceNote: referenceNote,
                receiptNumber: receiptNumber,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DealPaymentsTable, DealPayment>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DealPaymentsTable,
                    DealPayment
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DealPaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DealPaymentsTable,
      DealPayment,
      $$DealPaymentsTableFilterComposer,
      $$DealPaymentsTableOrderingComposer,
      $$DealPaymentsTableAnnotationComposer,
      $$DealPaymentsTableCreateCompanionBuilder,
      $$DealPaymentsTableUpdateCompanionBuilder,
      (
        DealPayment,
        BaseReferences<_$AppDatabase, $DealPaymentsTable, DealPayment>,
      ),
      DealPayment,
      PrefetchHooks Function()
    >;
typedef $$UserPreferencesTableCreateCompanionBuilder =
    UserPreferencesCompanion Function({
      required String userId,
      required String workspaceId,
      Value<String> themeMode,
      Value<bool> compactMode,
      Value<bool> remindersEnabled,
      Value<String> morningTime,
      Value<String> afternoonTime,
      Value<String> eveningTime,
      Value<bool> morningEnabled,
      Value<bool> afternoonEnabled,
      Value<bool> eveningEnabled,
      Value<bool> onboardingCompleted,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$UserPreferencesTableUpdateCompanionBuilder =
    UserPreferencesCompanion Function({
      Value<String> userId,
      Value<String> workspaceId,
      Value<String> themeMode,
      Value<bool> compactMode,
      Value<bool> remindersEnabled,
      Value<String> morningTime,
      Value<String> afternoonTime,
      Value<String> eveningTime,
      Value<bool> morningEnabled,
      Value<bool> afternoonEnabled,
      Value<bool> eveningEnabled,
      Value<bool> onboardingCompleted,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$UserPreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $UserPreferencesTable> {
  $$UserPreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get compactMode => $composableBuilder(
    column: $table.compactMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get remindersEnabled => $composableBuilder(
    column: $table.remindersEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get morningTime => $composableBuilder(
    column: $table.morningTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get afternoonTime => $composableBuilder(
    column: $table.afternoonTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eveningTime => $composableBuilder(
    column: $table.eveningTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get morningEnabled => $composableBuilder(
    column: $table.morningEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get afternoonEnabled => $composableBuilder(
    column: $table.afternoonEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get eveningEnabled => $composableBuilder(
    column: $table.eveningEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserPreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $UserPreferencesTable> {
  $$UserPreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get compactMode => $composableBuilder(
    column: $table.compactMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get remindersEnabled => $composableBuilder(
    column: $table.remindersEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get morningTime => $composableBuilder(
    column: $table.morningTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get afternoonTime => $composableBuilder(
    column: $table.afternoonTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eveningTime => $composableBuilder(
    column: $table.eveningTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get morningEnabled => $composableBuilder(
    column: $table.morningEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get afternoonEnabled => $composableBuilder(
    column: $table.afternoonEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get eveningEnabled => $composableBuilder(
    column: $table.eveningEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserPreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserPreferencesTable> {
  $$UserPreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<bool> get compactMode => $composableBuilder(
    column: $table.compactMode,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get remindersEnabled => $composableBuilder(
    column: $table.remindersEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get morningTime => $composableBuilder(
    column: $table.morningTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get afternoonTime => $composableBuilder(
    column: $table.afternoonTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get eveningTime => $composableBuilder(
    column: $table.eveningTime,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get morningEnabled => $composableBuilder(
    column: $table.morningEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get afternoonEnabled => $composableBuilder(
    column: $table.afternoonEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get eveningEnabled => $composableBuilder(
    column: $table.eveningEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UserPreferencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserPreferencesTable,
          UserPreference,
          $$UserPreferencesTableFilterComposer,
          $$UserPreferencesTableOrderingComposer,
          $$UserPreferencesTableAnnotationComposer,
          $$UserPreferencesTableCreateCompanionBuilder,
          $$UserPreferencesTableUpdateCompanionBuilder,
          (
            UserPreference,
            BaseReferences<
              _$AppDatabase,
              $UserPreferencesTable,
              UserPreference
            >,
          ),
          UserPreference,
          PrefetchHooks Function()
        > {
  $$UserPreferencesTableTableManager(
    _$AppDatabase db,
    $UserPreferencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserPreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserPreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserPreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<String> workspaceId = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<bool> compactMode = const Value.absent(),
                Value<bool> remindersEnabled = const Value.absent(),
                Value<String> morningTime = const Value.absent(),
                Value<String> afternoonTime = const Value.absent(),
                Value<String> eveningTime = const Value.absent(),
                Value<bool> morningEnabled = const Value.absent(),
                Value<bool> afternoonEnabled = const Value.absent(),
                Value<bool> eveningEnabled = const Value.absent(),
                Value<bool> onboardingCompleted = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserPreferencesCompanion(
                userId: userId,
                workspaceId: workspaceId,
                themeMode: themeMode,
                compactMode: compactMode,
                remindersEnabled: remindersEnabled,
                morningTime: morningTime,
                afternoonTime: afternoonTime,
                eveningTime: eveningTime,
                morningEnabled: morningEnabled,
                afternoonEnabled: afternoonEnabled,
                eveningEnabled: eveningEnabled,
                onboardingCompleted: onboardingCompleted,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                required String workspaceId,
                Value<String> themeMode = const Value.absent(),
                Value<bool> compactMode = const Value.absent(),
                Value<bool> remindersEnabled = const Value.absent(),
                Value<String> morningTime = const Value.absent(),
                Value<String> afternoonTime = const Value.absent(),
                Value<String> eveningTime = const Value.absent(),
                Value<bool> morningEnabled = const Value.absent(),
                Value<bool> afternoonEnabled = const Value.absent(),
                Value<bool> eveningEnabled = const Value.absent(),
                Value<bool> onboardingCompleted = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => UserPreferencesCompanion.insert(
                userId: userId,
                workspaceId: workspaceId,
                themeMode: themeMode,
                compactMode: compactMode,
                remindersEnabled: remindersEnabled,
                morningTime: morningTime,
                afternoonTime: afternoonTime,
                eveningTime: eveningTime,
                morningEnabled: morningEnabled,
                afternoonEnabled: afternoonEnabled,
                eveningEnabled: eveningEnabled,
                onboardingCompleted: onboardingCompleted,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserPreferencesTable, UserPreference>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $UserPreferencesTable,
                    UserPreference
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserPreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserPreferencesTable,
      UserPreference,
      $$UserPreferencesTableFilterComposer,
      $$UserPreferencesTableOrderingComposer,
      $$UserPreferencesTableAnnotationComposer,
      $$UserPreferencesTableCreateCompanionBuilder,
      $$UserPreferencesTableUpdateCompanionBuilder,
      (
        UserPreference,
        BaseReferences<_$AppDatabase, $UserPreferencesTable, UserPreference>,
      ),
      UserPreference,
      PrefetchHooks Function()
    >;
typedef $$SyncOutboxTableCreateCompanionBuilder =
    SyncOutboxCompanion Function({
      required String id,
      required String workspaceId,
      required String operationType,
      required String entityTable,
      required String entityId,
      required String payloadJson,
      required DateTime createdAt,
      Value<int> retryCount,
      Value<String?> lastError,
      Value<int> rowid,
    });
typedef $$SyncOutboxTableUpdateCompanionBuilder =
    SyncOutboxCompanion Function({
      Value<String> id,
      Value<String> workspaceId,
      Value<String> operationType,
      Value<String> entityTable,
      Value<String> entityId,
      Value<String> payloadJson,
      Value<DateTime> createdAt,
      Value<int> retryCount,
      Value<String?> lastError,
      Value<int> rowid,
    });

class $$SyncOutboxTableFilterComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operationType => $composableBuilder(
    column: $table.operationType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityTable => $composableBuilder(
    column: $table.entityTable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncOutboxTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operationType => $composableBuilder(
    column: $table.operationType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityTable => $composableBuilder(
    column: $table.entityTable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncOutboxTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get operationType => $composableBuilder(
    column: $table.operationType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityTable => $composableBuilder(
    column: $table.entityTable,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);
}

class $$SyncOutboxTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncOutboxTable,
          SyncOutboxData,
          $$SyncOutboxTableFilterComposer,
          $$SyncOutboxTableOrderingComposer,
          $$SyncOutboxTableAnnotationComposer,
          $$SyncOutboxTableCreateCompanionBuilder,
          $$SyncOutboxTableUpdateCompanionBuilder,
          (
            SyncOutboxData,
            BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxData>,
          ),
          SyncOutboxData,
          PrefetchHooks Function()
        > {
  $$SyncOutboxTableTableManager(_$AppDatabase db, $SyncOutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncOutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncOutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncOutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> workspaceId = const Value.absent(),
                Value<String> operationType = const Value.absent(),
                Value<String> entityTable = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncOutboxCompanion(
                id: id,
                workspaceId: workspaceId,
                operationType: operationType,
                entityTable: entityTable,
                entityId: entityId,
                payloadJson: payloadJson,
                createdAt: createdAt,
                retryCount: retryCount,
                lastError: lastError,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String workspaceId,
                required String operationType,
                required String entityTable,
                required String entityId,
                required String payloadJson,
                required DateTime createdAt,
                Value<int> retryCount = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncOutboxCompanion.insert(
                id: id,
                workspaceId: workspaceId,
                operationType: operationType,
                entityTable: entityTable,
                entityId: entityId,
                payloadJson: payloadJson,
                createdAt: createdAt,
                retryCount: retryCount,
                lastError: lastError,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncOutboxTable, SyncOutboxData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncOutboxTable,
                    SyncOutboxData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncOutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncOutboxTable,
      SyncOutboxData,
      $$SyncOutboxTableFilterComposer,
      $$SyncOutboxTableOrderingComposer,
      $$SyncOutboxTableAnnotationComposer,
      $$SyncOutboxTableCreateCompanionBuilder,
      $$SyncOutboxTableUpdateCompanionBuilder,
      (
        SyncOutboxData,
        BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxData>,
      ),
      SyncOutboxData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$WorkspacesTableTableManager get workspaces =>
      $$WorkspacesTableTableManager(_db, _db.workspaces);
  $$ClientsTableTableManager get clients =>
      $$ClientsTableTableManager(_db, _db.clients);
  $$DealsTableTableManager get deals =>
      $$DealsTableTableManager(_db, _db.deals);
  $$DealActivitiesTableTableManager get dealActivities =>
      $$DealActivitiesTableTableManager(_db, _db.dealActivities);
  $$DealPaymentsTableTableManager get dealPayments =>
      $$DealPaymentsTableTableManager(_db, _db.dealPayments);
  $$UserPreferencesTableTableManager get userPreferences =>
      $$UserPreferencesTableTableManager(_db, _db.userPreferences);
  $$SyncOutboxTableTableManager get syncOutbox =>
      $$SyncOutboxTableTableManager(_db, _db.syncOutbox);
}
